import { useEffect, useState } from 'react';

interface CoverImageProps {
  src: string;
  alt: string;
  className: string;
  loading?: 'lazy' | 'eager';
}

export function CoverImage({ src, alt, className, loading = 'lazy' }: CoverImageProps) {
  const [loaded, setLoaded] = useState(false);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    setLoaded(false);
    setFailed(false);
  }, [src]);

  if (failed) {
    return (
      <div
        role="img"
        aria-label={alt}
        className={`${className} bg-gradient-to-br from-ink-950 via-[#2a2110] to-gold-900/70`}
      />
    );
  }

  return (
    <img
      src={src}
      alt={alt}
      loading={loading}
      onLoad={() => setLoaded(true)}
      onError={() => setFailed(true)}
      className={`${className} bg-gradient-to-br from-ink-950 via-[#2a2110] to-gold-900/70 transition-[opacity,transform] duration-500 ${loaded ? 'opacity-100' : 'opacity-0'}`}
    />
  );
}
