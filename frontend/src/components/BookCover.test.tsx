import { fireEvent, render, screen } from '@testing-library/react'
import { describe, expect, it } from 'vitest'
import { BookCover } from './BookCover'

describe('BookCover', () => {
  it('draws the title and author when there is no artwork', () => {
    const { container } = render(<BookCover title="Clean Code" author="Robert C. Martin" isbn="9780132350884" />)
    expect(screen.getByText('Clean Code')).toBeInTheDocument()
    expect(screen.getByText('Robert C. Martin')).toBeInTheDocument()
    expect(container.querySelector('img')).toBeNull()
  })

  it('shows the supplied cover image', () => {
    render(<BookCover title="Dune" coverImageUrl="https://example.test/dune.jpg" />)
    expect(screen.getByRole('img', { name: 'Cover of Dune' }))
      .toHaveAttribute('src', 'https://example.test/dune.jpg')
  })

  it('falls back to the drawn cover when the image fails to load', () => {
    render(<BookCover title="Dune" coverImageUrl="https://example.test/missing.jpg" />)
    fireEvent.error(screen.getByRole('img', { name: 'Cover of Dune' }))
    expect(screen.getByText('Dune')).toBeInTheDocument()
  })

  it('gives a book the same colour every time', () => {
    const colour = (title: string) => (render(<BookCover title={title} />).container.firstChild as HTMLElement).style.background
    expect(colour('Sapiens')).toBe(colour('Sapiens'))
  })
})
