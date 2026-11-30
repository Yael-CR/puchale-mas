
import { Link } from 'react-router-dom'
import { ArrowRight } from 'lucide-react'

import { useAuctions } from '../hooks/useAuctions'
import AuctionCard from './AuctionCard'
import type { Auction } from '../types/auction'

type FeaturedStatus = 'active' | 'closing' | 'scheduled'

type FeaturedAuction = Auction & {
  status: FeaturedStatus
}

const statusPriority: Record<FeaturedStatus, number> = {
  active: 0,
  closing: 1,
  scheduled: 2,
}

const MAX_FEATURED_AUCTIONS = 4

function isFeaturedAuction(
  auction: Auction,
): auction is FeaturedAuction {
  return Object.prototype.hasOwnProperty.call(
    statusPriority,
    auction.status,
  )
}

export default function FeaturedAuctions() {
  const { auctions, loading, error } = useAuctions()

  const featuredAuctions = auctions
    .filter(isFeaturedAuction)
    .slice()
    .sort(
      (a, b) =>
        statusPriority[a.status] - statusPriority[b.status],
    )
    .slice(0, MAX_FEATURED_AUCTIONS)

  return (
    <section className="px-4 py-16 sm:px-8 sm:py-20">
      <div className="mx-auto w-full max-w-[1200px]">
        <header className="mb-8 flex flex-col gap-4 sm:mb-10 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <span className="mb-3 inline-block text-[10px] font-extrabold tracking-[2px] text-brand sm:text-xs">
              DESCUBRE
            </span>

            <h2 className="text-2xl font-bold tracking-tight text-text-primary sm:text-4xl">
              Subastas destacadas
            </h2>

            <p className="mt-3 max-w-[480px] text-sm leading-relaxed text-text-secondary sm:text-base">
              Encuentra productos interesantes y participa
              para llevarte tu próxima gran oportunidad.
            </p>
          </div>

          <Link
            to="/subastas"
            className="group inline-flex w-fit items-center gap-2 text-sm font-semibold text-brand transition-colors hover:text-text-primary"
          >
            Ver todas las subastas
            <ArrowRight className="h-4 w-4 transition-transform group-hover:translate-x-1" />
          </Link>
        </header>

        {/* Cargando */}
        {loading && (
          <div className="grid grid-cols-2 gap-3 sm:gap-4 md:grid-cols-3 lg:grid-cols-4 lg:gap-5">
            {Array.from({ length: 4 }).map((_, index) => (
              <div
                key={index}
                className="overflow-hidden rounded-xl border border-border bg-surface sm:rounded-2xl"
              >
                <div className="aspect-square animate-pulse bg-background sm:aspect-[4/3]" />

                <div className="space-y-3 p-3 sm:p-5">
                  <div className="h-4 w-3/4 animate-pulse rounded bg-background" />
                  <div className="h-6 w-1/2 animate-pulse rounded bg-background" />
                  <div className="h-10 animate-pulse rounded-lg bg-background" />
                </div>
              </div>
            ))}
          </div>
        )}

        {/* Error */}
        {!loading && error && (
          <div className="rounded-xl border border-border bg-surface p-6 text-center">
            <p className="text-sm text-text-secondary">
              No pudimos cargar las subastas en este momento.
            </p>

            <Link
              to="/subastas"
              className="mt-3 inline-block text-sm font-semibold text-brand hover:underline"
            >
              Ir a subastas
            </Link>
          </div>
        )}

        {/* Sin subastas */}
        {!loading && !error && featuredAuctions.length === 0 && (
          <div className="rounded-2xl border border-border bg-surface px-6 py-12 text-center">
            <h3 className="font-semibold text-text-primary">
              No hay subastas disponibles por ahora
            </h3>

            <p className="mt-2 text-sm text-text-secondary">
              Vuelve pronto para descubrir nuevas oportunidades.
            </p>

            <Link
              to="/catalogo"
              className="mt-5 inline-flex items-center gap-2 rounded-xl bg-brand px-5 py-3 text-sm font-bold text-black transition hover:brightness-110"
            >
              Explorar catálogo
              <ArrowRight className="h-4 w-4" />
            </Link>
          </div>
        )}

        {/* Subastas */}
        {!loading && !error && featuredAuctions.length > 0 && (
          <div className="grid grid-cols-2 gap-3 sm:gap-4 md:grid-cols-3 lg:grid-cols-4 lg:gap-5">
            {featuredAuctions.map((auction) => (
              <AuctionCard
                key={auction.id}
                auction={auction}
              />
            ))}
          </div>
        )}

        {/* CTA inferior */}
        {!loading && !error && featuredAuctions.length > 0 && (
          <div className="mt-8 flex justify-center sm:mt-10">
            <Link
              to="/subastas"
              className="inline-flex items-center gap-2 rounded-xl border border-border px-6 py-3 text-sm font-semibold text-text-primary transition-colors hover:border-brand/50 hover:bg-surface"
            >
              Explorar todas las subastas
              <ArrowRight className="h-4 w-4" />
            </Link>
          </div>
        )}
      </div>
    </section>
  )
}
