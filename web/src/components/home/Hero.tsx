import { ArrowUpRight } from 'lucide-react'
import heroImage from '../../assets/HeroHome.png'

function Hero() {
  return (
    <section className="relative isolate overflow-hidden bg-[#0a0f0a]">
      <div className="relative mx-auto flex w-full max-w-[1920px] flex-col xl:min-h-[560px] xl:flex-row xl:items-center xl:aspect-[1366/555]">

        {/* Imagen: ARRIBA en móvil/tablet, fondo en xl+ */}
        <div className="relative order-1 aspect-[4/3] w-full sm:aspect-[16/9] xl:absolute xl:inset-0 xl:order-none xl:aspect-auto">
          <img
            src={heroImage}
            alt="Descubre y participa en las subastas de Puchale+"
            className="block h-full w-full object-cover object-[70%_center] xl:object-right"
            fetchPriority="high"
          />

          {/* Móvil/tablet: degradado inferior para fundir la imagen con el texto */}
          <div className="pointer-events-none absolute inset-x-0 bottom-0 h-2/5 bg-gradient-to-t from-[#0a0f0a] via-[#0a0f0a]/70 to-transparent xl:hidden" />

          {/* Desktop: degradado lateral para legibilidad del texto */}
          <div className="pointer-events-none absolute inset-0 hidden bg-gradient-to-r from-[#0a0f0a]/90 via-[#0a0f0a]/40 via-35% to-transparent to-60% xl:block" />

          {/* Desktop: funde el borde inferior con la siguiente sección */}
          <div className="pointer-events-none absolute inset-x-0 bottom-0 hidden h-24 bg-gradient-to-t from-[#0a0f0a] to-transparent xl:block" />
        </div>

        {/* Contenido: DEBAJO en móvil/tablet, encima de la imagen en xl+ */}
        <div className="relative z-10 order-2 -mt-8 w-full max-w-[600px] px-4 pb-12 sm:-mt-12 sm:px-8 sm:pb-16 xl:order-none xl:mt-0 xl:px-16 xl:py-20">
          <span className="mb-5 inline-flex items-center gap-2 rounded-full border border-brand/25 bg-black/30 px-3 py-1.5 text-[10px] font-extrabold tracking-[1.8px] text-brand backdrop-blur-sm sm:mb-6 sm:text-xs">
            <span className="size-2 rounded-full bg-brand shadow-[0_0_10px_#a3ff00]" />
            COMPRA · OFRECE · GANA
          </span>

          <h1 className="m-0 text-[clamp(40px,11vw,64px)] leading-[0.95] font-extrabold tracking-[-0.04em] text-text-primary xl:text-[clamp(56px,5.2vw,88px)]">
            Cada oferta
            <br />
            <span className="text-brand">cuenta.</span>
          </h1>

          <p className="mt-5 max-w-[460px] text-base leading-relaxed text-text-secondary sm:mt-6 sm:text-lg">
            Descubre productos, participa en subastas y encuentra
            oportunidades para llevarte eso que tanto quieres.
          </p>

          {/* Acciones */}
          <div className="mt-7 flex flex-col gap-3 sm:mt-8 sm:flex-row">
            <a
              href="/subastas"
              className="inline-flex min-h-12 items-center justify-center gap-2 rounded-xl bg-brand px-6 text-sm font-bold text-black transition-all duration-200 hover:brightness-110 hover:shadow-[0_0_25px_rgba(163,255,0,0.25)]"
            >
              Explorar subastas
              <ArrowUpRight className="h-4 w-4" />
            </a>

            <a
              href="/catalogo"
              className="inline-flex min-h-12 items-center justify-center rounded-xl border border-border bg-black/20 px-6 text-sm font-semibold text-text-primary backdrop-blur-sm transition-colors hover:border-brand/50 hover:bg-surface"
            >
              Ver catálogo
            </a>
          </div>

          {/* Mensaje de confianza */}
          <div className="mt-7 flex flex-wrap items-center gap-x-6 gap-y-3 text-xs text-text-muted sm:mt-8">
            <span className="flex items-center gap-2">
              <span className="text-brand">✦</span>
              Subastas dinámicas
            </span>

            <span className="flex items-center gap-2">
              <span className="text-brand">✦</span>
              Nuevas oportunidades
            </span>
          </div>
        </div>
      </div>
    </section>
  )
}

export default Hero