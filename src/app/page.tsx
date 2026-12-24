import { ThemeToggle } from '@/components/theme-toggle';

export default function HomePage() {
  return (
    <main className="mx-auto flex min-h-screen max-w-5xl flex-col justify-center gap-8 px-6 py-16">
      <div className="flex items-center justify-between gap-4">
        <p className="text-sm font-semibold tracking-[0.18em] text-cyan-700 uppercase dark:text-cyan-300">
          New Wave Sistemas Digitais
        </p>
        <ThemeToggle />
      </div>
      <section className="max-w-3xl space-y-5">
        <p className="text-sm font-medium text-slate-500 dark:text-slate-400">
          Nova plataforma · ambiente local
        </p>
        <h1 className="text-4xl font-semibold tracking-tight sm:text-6xl">
          A fundação técnica está pronta para evoluir.
        </h1>
        <p className="max-w-2xl text-lg leading-8 text-slate-600 dark:text-slate-300">
          Este espaço é a base local da nova aplicação. O site atual e seus
          arquivos históricos permanecem preservados enquanto a arquitetura é
          validada.
        </p>
      </section>
    </main>
  );
}
