import { useEffect, useState } from 'react';

interface CoverImageProps {
  src: string | null;
  alt: string;
  fallbackLabel: string;
  className: string;
}

const fallbackClasses = 'bg-gradient-to-br from-ink-950 via-[#2a2110] to-gold-900/70';

export function CoverImage({ src, alt, fallbackLabel, className }: CoverImageProps) {
  const [loaded, setLoaded] = useState(false);
  const [failed, setFailed] = useState(!src);

  useEffect(() => {
    setLoaded(false);
    setFailed(!src);
  }, [src]);

  if (failed) {
    return (
      <div
        role="img"
        aria-label={alt}
        className={`${className} ${fallbackClasses} flex items-end p-4`}
      >
        <span className="rounded-full border border-gold-500/30 bg-ink-950/75 px-3 py-1 text-xs font-medium tracking-wide text-gold-300 backdrop-blur-sm">
          {fallbackLabel}
        </span>
      </div>
    );
  }

  return (
    <div className={`relative h-full w-full ${fallbackClasses}`}>
      <img
        src={src ?? undefined}
        alt={alt}
        loading="eager"
        onLoad={() => setLoaded(true)}
        onError={() => setFailed(true)}
        className={`relative ${className} transition-[opacity,transform] duration-500 ${loaded ? 'opacity-100' : 'opacity-0'}`}
      />
    </div>
  );
}
