import { Link } from 'react-router-dom'
import { Package, Gavel, Zap, ArrowRight } from 'lucide-react'
import type { Auction } from '../types/auction'

interface AuctionCardProps {
  auction: Auction
}

const currencyFormatter = new Intl.NumberFormat('es-MX', {
  style: 'currency',
  currency: 'MXN',
  maximumFractionDigits: 2,
})

type StatusConfig = {
  label: string
  dot: string
  live: boolean // subasta en la que todavía se puede pujar
  ended: boolean // subasta terminada (se atenúa la imagen)
  priceLabel: string
  cta: string
}

const statusConfig: Record<string, StatusConfig> = {
  scheduled: {
    label: 'Programada',
    dot: 'bg-sky-400',
    live: false,
    ended: false,
    priceLabel: 'Precio inicial',
    cta: 'Ver detalles',
  },
  active: {
    label: 'En curso',
    dot: 'bg-brand',
    live: true,
    ended: false,
    priceLabel: 'Precio actual',
    cta: 'Pujar ahora',
  },
  closing: {
    label: 'Cerrando',
    dot: 'bg-amber-400',
    live: true,
    ended: false,
    priceLabel: 'Precio actual',
    cta: 'Pujar ahora',
  },
  finished: {
    label: 'Finalizada',
    dot: 'bg-text-muted',
    live: false,
    ended: true,
    priceLabel: 'Precio final',
    cta: 'Ver resultado',
  },
  no_winner: {
    label: 'Sin ganador',
    dot: 'bg-text-muted',
    live: false,
    ended: true,
    priceLabel: 'Último precio',
    cta: 'Ver resultado',
  },
}

// Genera una versión dinámica de la URL según la última actualización.
const getImageUrl = (url: string, updatedAt: string) => {
  const version = new Date(updatedAt).getTime()
  const separator = url.includes('?') ? '&' : '?'

  return `${url}${separator}v=${version}`
}

export default function AuctionCard({ auction }: AuctionCardProps) {
  const mainImage = auction.product.images
    ?.slice()
    .sort((a, b) => a.position - b.position)[0]

  const status: StatusConfig = statusConfig[auction.status] ?? {
    label: auction.status,
    dot: 'bg-text-muted',
    live: false,
    ended: false,
    priceLabel: 'Precio actual',
    cta: 'Ver detalles',
  }

  const isExpress = auction.type === 'express'

  return (
    <Link
      to={`/subastas/${auction.id}`}
      className="group relative flex h-full min-w-0 flex-col overflow-hidden rounded-2xl border border-border bg-surface transition duration-200 hover:border-brand/60 hover:shadow-lg hover:shadow-brand/10 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand motion-safe:hover:-translate-y-0.5"
    >
      {/* Imagen */}
      <div className="relative aspect-square overflow-hidden bg-background sm:aspect-[4/3]">
        {mainImage?.url ? (
          <img
            src={getImageUrl(mainImage.url, mainImage.updated_at)}
            alt={auction.product.title}
            loading="lazy"
            className={`h-full w-full object-cover transition duration-500 motion-safe:group-hover:scale-105 ${
              status.ended ? 'opacity-70 grayscale-[40%]' : ''
            }`}
          />
        ) : (
          <div className="flex h-full w-full flex-col items-center justify-center gap-2 text-text-muted">
            <Package className="h-8 w-8 sm:h-10 sm:w-10" strokeWidth={1.2} />
            <span className="text-[10px] sm:text-xs">Imagen próximamente</span>
          </div>
        )}

        {/* Degradado para que los badges siempre se lean */}
        <div className="pointer-events-none absolute inset-x-0 top-0 h-16 bg-gradient-to-b from-black/50 to-transparent" />

        {/* Tipo de subasta */}
        <span className="absolute left-2 top-2 inline-flex items-center gap-1 rounded-full bg-background/80 px-2 py-1 text-[10px] font-semibold text-text-primary ring-1 ring-white/10 backdrop-blur-md sm:left-2.5 sm:top-2.5 sm:text-[11px]">
          {isExpress && <Zap className="h-3 w-3 text-brand" fill="currentColor" />}
          {isExpress ? 'Express' : 'Estándar'}
        </span>

        {/* Estado */}
        <span className="absolute right-2 top-2 inline-flex items-center gap-1.5 rounded-full bg-background/80 px-2 py-1 text-[10px] font-semibold text-text-primary ring-1 ring-white/10 backdrop-blur-md sm:right-2.5 sm:top-2.5 sm:text-[11px]">
          <span className="relative flex h-1.5 w-1.5">
            {status.live && (
              <span
                className={`absolute inline-flex h-full w-full rounded-full opacity-70 motion-safe:animate-ping ${status.dot}`}
              />
            )}
            <span
              className={`relative inline-flex h-1.5 w-1.5 rounded-full ${status.dot}`}
            />
          </span>
          {status.label}
        </span>
      </div>

      {/* Contenido */}
      <div className="flex flex-1 flex-col gap-2.5 p-3 sm:gap-3 sm:p-4">
        <div className="min-w-0">
          <h2 className="line-clamp-1 text-sm font-semibold text-text-primary sm:text-base">
            {auction.product.title}
          </h2>

          {auction.product.condition && (
            <p className="mt-0.5 truncate text-[11px] text-text-secondary first-letter:uppercase sm:text-xs">
              {auction.product.condition}
            </p>
          )}

          {/* La descripción solo aparece desde tablet para mantener la card compacta en móvil */}
          {auction.product.description && (
            <p className="mt-2 hidden line-clamp-2 text-[13px] leading-snug text-text-secondary sm:block">
              {auction.product.description}
            </p>
          )}
        </div>

        {/* Precio: se pega al fondo para alinear todas las cards de la fila */}
        <div className="mt-auto rounded-xl bg-background px-3 py-2.5 sm:py-3">
          <div className="flex items-center justify-between gap-2">
            <span className="truncate text-[11px] text-text-secondary sm:text-xs">
              {status.priceLabel}
            </span>

            {!status.ended && (
              <span
                title="Incremento mínimo por puja"
                className="shrink-0 rounded-full bg-brand/10 px-2 py-0.5 text-[10px] font-semibold text-brand sm:text-[11px]"
              >
                +{currencyFormatter.format(auction.increment_amount)}
              </span>
            )}
          </div>

          <p
            className={`mt-1 truncate text-xl font-bold tabular-nums sm:text-2xl ${
              status.ended ? 'text-text-primary' : 'text-brand'
            }`}
          >
            {currencyFormatter.format(auction.current_price)}
          </p>
        </div>

        {/* CTA: la card completa es el enlace, esto solo comunica la acción */}
        <span
          className={`flex items-center justify-center gap-2 rounded-xl py-2 text-xs font-semibold transition-colors sm:text-sm ${
            status.live
              ? 'bg-brand text-black group-hover:brightness-110'
              : 'border border-border text-text-primary group-hover:border-brand/60 group-hover:text-brand'
          }`}
        >
          {status.live ? (
            <Gavel className="h-3.5 w-3.5 sm:h-4 sm:w-4" />
          ) : null}
          {status.cta}
          {!status.live && (
            <ArrowRight className="h-3.5 w-3.5 transition-transform motion-safe:group-hover:translate-x-0.5 sm:h-4 sm:w-4" />
          )}
        </span>
      </div>
    </Link>
  )
}