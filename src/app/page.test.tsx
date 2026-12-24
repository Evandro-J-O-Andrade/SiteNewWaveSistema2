import { render, screen } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import HomePage from './page';

describe('página inicial da fundação', () => {
  it('apresenta a New Wave e informa que é um ambiente local', () => {
    render(<HomePage />);

    expect(
      screen.getByRole('heading', {
        name: 'A fundação técnica está pronta para evoluir.',
      }),
    ).toBeInTheDocument();
    expect(
      screen.getByText('Nova plataforma · ambiente local'),
    ).toBeInTheDocument();
  });
});
