
import Hero from '../../../components/home/Hero'
import HowItWorks from '../../../components/home/HowItWorks'
import FeaturedAuctions from '../../auctions/components/FeaturedAuctions'

export default function HomePage() {
  return (
    <main className="min-h-[calc(100vh-65px)] bg-background">
      {/* Presentación principal */}
      <Hero />

      {/* Subastas disponibles */}
      <FeaturedAuctions />

      {/* Cómo funciona Puchale+ */}
      <HowItWorks />

      {/* Footer */}
      <footer className="border-t border-border px-4 py-6 sm:px-8">
        <div className="mx-auto flex w-full max-w-[1200px] flex-col justify-between gap-3 text-[10px] font-bold tracking-[0.8px] text-text-muted sm:flex-row sm:items-center">
          <span>PUCHALE+ © 2026</span>
          <span>Compra · Ofrece · Gana</span>
        </div>
      </footer>
    </main>
  )
}
