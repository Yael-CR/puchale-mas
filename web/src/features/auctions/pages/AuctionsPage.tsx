import { useAuctions } from '../hooks/useAuctions'
import AuctionCard from '../components/AuctionCard'

function GridSkeleton() {
  return (
    <div
      className="grid grid-cols-2 gap-3 sm:gap-4 md:grid-cols-3 lg:grid-cols-4 lg:gap-5"
      aria-hidden="true"
    >
      {Array.from({ length: 8 }).map((_, i) => (
        <div
          key={i}
          className="overflow-hidden rounded-2xl border border-border bg-surface motion-safe:animate-pulse"
        >
          <div className="aspect-square bg-border/40 sm:aspect-[4/3]" />
          <div className="space-y-3 p-3 sm:p-4">
            <div className="h-4 w-3/4 rounded bg-border/50" />
            <div className="h-3 w-1/2 rounded bg-border/40" />
            <div className="mt-4 h-14 rounded-xl bg-border/40" />
            <div className="h-9 rounded-xl bg-border/40" />
          </div>
        </div>
      ))}
    </div>
  )
}

export default function AuctionsPage() {
  const { auctions, loading, error } = useAuctions()

  return (
    <main className="min-h-[calc(100vh-65px)] bg-background px-3 py-6 sm:px-8 sm:py-8">
      <div className="mx-auto w-full max-w-[1200px]">
        <header className="mb-5 flex items-baseline justify-between gap-3 sm:mb-6">
          <h1 className="text-xl font-bold text-text-primary sm:text-2xl">
            Subastas
          </h1>

          {!loading && !error && auctions.length > 0 && (
            <p className="text-xs text-text-secondary sm:text-sm">
              {auctions.length}{' '}
              {auctions.length === 1 ? 'subasta disponible' : 'subastas disponibles'}
            </p>
          )}
        </header>

        {loading && (
          <div role="status" aria-live="polite">
            <span className="sr-only">Cargando subastas...</span>
            <GridSkeleton />
          </div>
        )}

        {error && (
          <div
            role="alert"
            className="mx-auto max-w-md rounded-2xl border border-red-500/30 bg-red-500/10 p-6 text-center"
          >
            <h2 className="font-semibold text-text-primary">
              No pudimos cargar las subastas
            </h2>
            <p className="mt-2 text-sm text-text-secondary">{error}</p>
            <button
              type="button"
              onClick={() => window.location.reload()}
              className="mt-5 rounded-full border border-border bg-surface px-5 py-2 text-sm font-medium text-text-primary transition-colors hover:border-brand focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand"
            >
              Reintentar
            </button>
          </div>
        )}

        {!loading && !error && auctions.length === 0 && (
          <div className="mx-auto max-w-md rounded-2xl border border-dashed border-border bg-surface p-8 text-center">
            <h2 className="font-semibold text-text-primary">
              Aún no hay subastas
            </h2>
            <p className="mt-2 text-sm text-text-secondary">
              Cuando se publiquen nuevos lotes los verás aquí.
            </p>
          </div>
        )}

        {!loading && !error && auctions.length > 0 && (
          <div className="grid grid-cols-2 gap-3 sm:gap-4 md:grid-cols-3 lg:grid-cols-4 lg:gap-5">
            {auctions.map((auction) => (
              <AuctionCard key={auction.id} auction={auction} />
            ))}
          </div>
        )}
      </div>
    </main>
  )
}