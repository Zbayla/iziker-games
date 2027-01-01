import AsyncStorage from '@react-native-async-storage/async-storage';
import * as Haptics from 'expo-haptics';
import { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Platform, StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { drop, movingX, newTower, score, top } from './rules.mjs';

const SLAB = 30;
const BEST = 'stack.best';

const hue = (level) => (11 + level * 5) % 360;
const face = (level) => `hsl(${hue(level)}, 88%, 68%)`;
const edge = (level) => `hsl(${hue(level)}, 44%, 52%)`;
const sky = (level) => `hsl(${(hue(level) + 216) % 360}, 38%, 17%)`;

function buzz(result) {
  if (Platform.OS === 'web') return;
  if (result === 'trimmed') Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
  else if (result === 'perfect') Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success);
  else Haptics.notificationAsync(Haptics.NotificationFeedbackType.Error);
}

export default function Stack() {
  const { width, height } = useWindowDimensions();
  const unit = Math.min(width * 0.56, 340);
  const baseY = height * 0.24;

  const [phase, setPhase] = useState('ready');
  const [tower, setTower] = useState(newTower);
  const [piece, setPiece] = useState(null);
  const [best, setBest] = useState(0);

  const slabX = useRef(new Animated.Value(0)).current;
  const climb = useRef(new Animated.Value(0)).current;
  const zoom = useRef(new Animated.Value(1)).current;
  const fall = useRef(new Animated.Value(0)).current;
  const glow = useRef(new Animated.Value(0)).current;
  const clock = useRef({ start: 0, last: 0, overAt: 0 }).current;

  const points = score(tower);

  useEffect(() => {
    AsyncStorage.getItem(BEST).then((saved) => setBest(Number(saved) || 0)).catch(() => {});
  }, []);

  useEffect(() => {
    if (phase !== 'playing') return;
    let frame;
    clock.start = clock.last = performance.now();
    const step = () => {
      const now = performance.now();
      // Coming back from the background must not count as time played.
      if (now - clock.last > 250) clock.start += now - clock.last;
      clock.last = now;
      slabX.setValue(movingX(points, (now - clock.start) / 1000) * unit);
      frame = requestAnimationFrame(step);
    };
    step();
    return () => cancelAnimationFrame(frame);
  }, [phase, points, unit, clock, slabX]);

  useEffect(() => {
    Animated.timing(climb, {
      toValue: Math.max(0, tower.slabs.length - 5) * SLAB, duration: 220, useNativeDriver: Platform.OS !== 'web',
    }).start();
  }, [tower.slabs.length, climb]);

  function animate(value, duration, easing) {
    value.setValue(0);
    Animated.timing(value, { toValue: 1, duration, easing, useNativeDriver: Platform.OS !== 'web' }).start();
  }

  function start() {
    climb.setValue(0);
    zoom.setValue(1);
    setPiece(null);
    setTower(newTower());
    setPhase('playing');
  }

  /** One tap does everything: start, drop, play again. */
  function tap() {
    const now = performance.now();
    if (phase === 'ready') return start();
    if (phase === 'over') return now - clock.overAt > 600 ? start() : undefined;

    const next = drop(tower, movingX(points, (now - clock.start) / 1000));
    buzz(next.result);
    setTower(next.tower);
    if (next.cut) {
      setPiece({ ...next.cut, level: tower.slabs.length, side: next.cut.x > top(tower).x ? 1 : -1 });
      animate(fall, 1100, Easing.in(Easing.quad));
    } else {
      animate(glow, 450);
    }
    if (next.result === 'missed') {
      clock.overAt = now;
      setPhase('over');
      if (points > best) {
        setBest(points);
        AsyncStorage.setItem(BEST, String(points)).catch(() => {});
      }
      Animated.timing(zoom, {
        toValue: Math.min(1, (height * 0.42) / (tower.slabs.length * SLAB)),
        duration: 500, useNativeDriver: Platform.OS !== 'web',
      }).start();
      Animated.timing(climb, { toValue: 0, duration: 500, useNativeDriver: Platform.OS !== 'web' }).start();
    }
  }

  const slabStyle = (slab, level) => ({
    position: 'absolute', height: SLAB, width: slab.width * unit,
    left: width / 2 + (slab.x - slab.width / 2) * unit, bottom: baseY + level * SLAB,
    backgroundColor: face(level), borderBottomWidth: 8, borderBottomColor: edge(level),
  });
  const last = tower.slabs.length - 1;
  const streaking = tower.streak > 0;

  return (
    <View
      style={[styles.screen, { backgroundColor: sky(last) }]}
      onStartShouldSetResponder={() => true}
      onResponderGrant={tap}
      accessibilityRole="button"
      accessibilityLabel={phase === 'playing' ? 'Drop the slab' : 'Play'}
    >
      <Animated.View
        style={[StyleSheet.absoluteFill, { transformOrigin: [width / 2, height - baseY, 0],
          transform: [{ scale: zoom }, { translateY: climb }] }]}
      >
        <View style={{ position: 'absolute', left: (width - unit) / 2, width: unit, height: height * 2,
          top: height - baseY, backgroundColor: `hsl(${hue(0)}, 40%, 44%)` }} />
        {tower.slabs.map((slab, level) => <View key={level} style={slabStyle(slab, level)} />)}
        {streaking && (
          <Animated.View style={[slabStyle(top(tower), last), styles.glow,
            { opacity: glow.interpolate({ inputRange: [0, 1], outputRange: [1, 0] }) }]} />
        )}
        {piece && (
          <Animated.View style={[slabStyle(piece, piece.level), { transform: [
            { translateX: fall.interpolate({ inputRange: [0, 1], outputRange: [0, piece.side * 60] }) },
            { translateY: fall.interpolate({ inputRange: [0, 1], outputRange: [0, height + piece.level * SLAB] }) },
            { rotate: fall.interpolate({ inputRange: [0, 1], outputRange: ['0deg', `${piece.side * 90}deg`] }) },
          ] }]} />
        )}
        {phase === 'playing' && (
          <Animated.View style={[slabStyle({ x: 0, width: top(tower).width }, last + 1),
            { transform: [{ translateX: slabX }] }]} />
        )}
      </Animated.View>

      <View style={[styles.words, { top: height * 0.13 }]}>
        <Text style={phase === 'ready' ? styles.title : styles.score}>{phase === 'ready' ? 'Stack' : points}</Text>
        {phase !== 'playing' && (
          <Text style={styles.hint}>{phase === 'over' ? `Best ${best}. Tap to play again` : 'Tap to drop each slab'}</Text>
        )}
      </View>
    </View>
  );
}

const font = Platform.select({ ios: 'Avenir Next', default: 'Avenir Next, Avenir, system-ui, sans-serif' });
const styles = StyleSheet.create({
  screen: { flex: 1, overflow: 'hidden', userSelect: 'none' },
  words: { position: 'absolute', left: 0, right: 0, alignItems: 'center', pointerEvents: 'none' },
  title: { fontFamily: font, fontSize: 60, fontWeight: '800', color: 'white' },
  score: { fontFamily: font, fontSize: 84, fontWeight: '700', color: 'white', fontVariant: ['tabular-nums'] },
  hint: { fontFamily: font, fontSize: 19, fontWeight: '600', color: 'white', opacity: 0.85 },
  glow: { backgroundColor: 'transparent', borderWidth: 3, borderBottomWidth: 3, borderColor: 'white', borderBottomColor: 'white' },
});
