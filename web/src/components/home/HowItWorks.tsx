
import { Search, Gavel, Trophy } from 'lucide-react'

const steps = [
  {
    number: '01',
    title: 'Descubre',
    description:
      'Explora productos interesantes y encuentra las subastas que despierten tu interés.',
    icon: Search,
  },
  {
    number: '02',
    title: 'Participa',
    description:
      'Realiza tus ofertas y sigue el desarrollo de las subastas en tiempo real.',
    icon: Gavel,
  },
  {
    number: '03',
    title: 'Gana',
    description:
      'Si tu oferta resulta ganadora, podrás continuar con el proceso para conseguir tu producto.',
    icon: Trophy,
  },
]

export default function HowItWorks() {
  return (
    <section className="border-y border-border bg-surface/40 px-4 py-16 sm:px-8 sm:py-20">
      <div className="mx-auto w-full max-w-[1200px]">
        <header className="mx-auto mb-12 max-w-[620px] text-center sm:mb-16">
          <span className="mb-3 inline-block text-[10px] font-extrabold tracking-[2px] text-brand sm:text-xs">
            ASÍ DE FÁCIL
          </span>

          <h2 className="text-2xl font-bold tracking-tight text-text-primary sm:text-4xl">
            Tu próxima oportunidad está a tres pasos
          </h2>

          <p className="mt-4 text-sm leading-relaxed text-text-secondary sm:text-base">
            Participar en Puchale+ es sencillo. Descubre, ofrece y
            encuentra nuevas oportunidades.
          </p>
        </header>

        <div className="grid gap-5 md:grid-cols-3 md:gap-6">
          {steps.map((step) => {
            const Icon = step.icon

            return (
              <article
                key={step.number}
                className="group relative rounded-2xl border border-border bg-background p-6 transition-all duration-300 hover:-translate-y-1 hover:border-brand/40 sm:p-8"
              >
                <div className="mb-8 flex items-center justify-between">
                  <div className="flex h-12 w-12 items-center justify-center rounded-xl border border-brand/20 bg-brand/10 text-brand transition-colors group-hover:bg-brand group-hover:text-black">
                    <Icon className="h-6 w-6" />
                  </div>

                  <span className="text-3xl font-black tracking-tight text-text-muted/30">
                    {step.number}
                  </span>
                </div>

                <h3 className="text-xl font-bold text-text-primary">
                  {step.title}
                </h3>

                <p className="mt-3 text-sm leading-relaxed text-text-secondary">
                  {step.description}
                </p>
              </article>
            )
          })}
        </div>
      </div>
    </section>
  )
}
