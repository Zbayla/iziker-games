import { StatusBar } from 'expo-status-bar';
import Stack from './games/stack/Stack';

// The game you are working on. It reloads on the phone each time a file is saved.
export default function App() {
  return (
    <>
      <StatusBar hidden />
      <Stack />
    </>
  );
}
