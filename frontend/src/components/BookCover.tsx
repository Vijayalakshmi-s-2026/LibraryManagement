import { useState } from 'react'

type Size = 'xs' | 'sm' | 'md' | 'lg' | 'fill'

const SIZES: Record<Size, string> = {
  xs: 'w-10',
  sm: 'w-16',
  md: 'w-28',
  lg: 'w-48 sm:w-56',
  fill: 'w-full',
}

/** Cover colours, chosen from the title. */
const PLAIN = ['#1c3d5a', '#7a2e2e', '#2f5d50', '#5b3f8c', '#8a5a1f', '#2b2b2e', '#a33d5c', '#36577a']

/**
 * Shows the book's artwork when it has one. Otherwise it draws a plain coloured cover with the
 * title and author, the way Apple Books shows books without artwork. The colour comes from the
 * title, so a book always looks the same.
 */
export function BookCover({ title, author, coverImageUrl, size = 'md', className = '' }: {
  title: string
  author?: string
  /** Stock or placeholder artwork. Falls back to the generated cover when missing or broken. */
  coverImageUrl?: string | null
  /** Accepted for compatibility with existing callers; the generated cover no longer uses it. */
  isbn?: string
  size?: Size
  className?: string
}) {
  const [failedUrl, setFailedUrl] = useState<string | null>(null)
  const color = PLAIN[[...title].reduce((h, c) => (h * 31 + c.charCodeAt(0)) % 9973, 7) % PLAIN.length]
  const tiny = size === 'xs' || size === 'sm'
  const showImage = Boolean(coverImageUrl) && failedUrl !== coverImageUrl

  return (
    <div
      className={`relative flex aspect-[2/3] shrink-0 flex-col justify-between overflow-hidden rounded-[4px] text-white
        shadow-[0_1px_2px_rgba(0,0,0,0.12),0_6px_16px_-6px_rgba(0,0,0,0.25)] ${SIZES[size]} ${className}`}
      style={showImage ? undefined : { background: `linear-gradient(180deg, ${color}, color-mix(in srgb, ${color} 78%, black))` }}
    >
      {showImage ? (
        <img
          src={coverImageUrl as string}
          alt={`Cover of ${title}`}
          loading="lazy"
          className="absolute inset-0 h-full w-full object-cover"
          onError={() => setFailedUrl(coverImageUrl as string)}
        />
      ) : (
        <>
          <span aria-hidden className={`font-display leading-[1.1] font-bold tracking-tight ${tiny ? 'line-clamp-4 p-1.5 text-[8px]' : size === 'md' ? 'line-clamp-5 p-2.5 text-[13px]' : 'line-clamp-5 p-4 text-xl'}`}>
            {title}
          </span>
          {author && !tiny && (
            <span aria-hidden className={`text-white/75 ${size === 'md' ? 'p-2.5 pt-0 text-[9px]' : 'p-4 pt-0 text-xs'}`}>{author}</span>
          )}
          <span aria-hidden className="pointer-events-none absolute inset-y-0 left-0 w-[3px] bg-gradient-to-r from-black/25 to-transparent" />
        </>
      )}
    </div>
  )
}
