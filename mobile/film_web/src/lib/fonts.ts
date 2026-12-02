import { useEffect, useState } from "react";

export const serif = { fontFamily: '"Lora", Georgia, serif' };
export const normal = { fontFamily: '"Manjari", "Lora", sans-serif' };

export const useFontsReady = () => {
  const [ready, setReady] = useState(false);

  useEffect(() => {
    let active = true;
    void Promise.all([
      document.fonts.load('400 32px "Lora"'),
      document.fonts.load('700 32px "Lora"'),
      document.fonts.load('400 32px "Manjari"'),
    ]).then(
      () => { if (active) setReady(true); },
      () => { if (active) setReady(true); },
    );
    return () => { active = false; };
  }, []);

  return ready;
};
