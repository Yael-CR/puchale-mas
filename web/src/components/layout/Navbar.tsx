import { useState } from 'react'
import { Link, NavLink } from 'react-router-dom'
import {
  UserRound,
  House,
  Gavel,
  Grid2X2,
  Package,
  type LucideIcon,
} from 'lucide-react'

import ThemeToggle from './ThemeToggle'
import AuthCard from '../auth/AuthCard'
import { useAuth } from '../../features/auth/hooks/useAuth'
import puchaleIcon from '../../images/puchale-icon.png'

type NavItem = { to: string; label: string; end?: boolean }
type MobileNavItem = NavItem & { icon: LucideIcon }

const DESKTOP_LINKS: NavItem[] = [
  { to: '/subastas', label: 'Subastas' },
  { to: '/catalogo', label: 'Catálogo' },
  { to: '/productos', label: 'Mis productos', end: true },
]

// TODO: apuntan a /subastas temporalmente
const PLAIN_LINKS: NavItem[] = [
  { to: '/subastas', label: 'Categorías' },
  { to: '/subastas', label: 'Próximos Lotes' },
]

const MOBILE_LINKS: MobileNavItem[] = [
  { to: '/', label: 'Inicio', icon: House, end: true },
  { to: '/subastas', label: 'Subastas', icon: Gavel },
  { to: '/catalogo', label: 'Catálogo', icon: Grid2X2 },
  { to: '/productos', label: 'Productos', icon: Package, end: true },
]

const ACTIVE = 'text-brand'
const INACTIVE = 'text-text-secondary hover:text-text-primary'

const desktopLinkClass = ({ isActive }: { isActive: boolean }) =>
  `whitespace-nowrap text-[13px] font-medium transition-colors ${
    isActive ? ACTIVE : INACTIVE
  }`

const mobileLinkClass = ({ isActive }: { isActive: boolean }) =>
  `flex min-w-0 flex-1 flex-col items-center justify-center gap-1 py-2 transition-colors ${
    isActive ? ACTIVE : INACTIVE
  }`

function Navbar() {
  const [isProfileOpen, setIsProfileOpen] = useState(false)
  const { session, loading, error, signInWithGoogle, signOut } = useAuth()

  const avatarLabel = session?.user.email?.slice(0, 2).toUpperCase() ?? 'ME'
  const toggleProfile = () => setIsProfileOpen((prev) => !prev)

  const handleSignOut = () => {
    setIsProfileOpen(false)
    void signOut()
  }

  return (
    <>
      {/* Navbar superior */}
      <nav className="sticky top-0 z-50 w-full border-b border-border bg-surface">
        <div className="mx-auto flex min-h-[64px] w-full max-w-[1600px] items-center justify-between gap-3 px-3 sm:min-h-[72px] sm:px-6 lg:px-8">
          {/* Logo y navegación escritorio */}
          <div className="flex min-w-0 items-center gap-6 xl:gap-10">
            <Link
              to="/"
              aria-label="Puchale+ inicio"
              className="group flex shrink-0 items-center"
            >
              <img
                src={puchaleIcon}
                alt="Puchale+"
                className="h-11 w-auto max-w-[170px] object-contain transition-transform duration-200 group-hover:scale-105 sm:h-14 sm:max-w-[260px]"
              />
            </Link>

            <div className="hidden items-center gap-5 lg:flex">
              {DESKTOP_LINKS.map(({ to, label, end }) => (
                <NavLink key={label} to={to} end={end} className={desktopLinkClass}>
                  {label}
                </NavLink>
              ))}

              {PLAIN_LINKS.map(({ to, label }) => (
                <Link
                  key={label}
                  to={to}
                  className={`whitespace-nowrap text-[13px] font-medium transition-colors ${INACTIVE}`}
                >
                  {label}
                </Link>
              ))}
            </div>
          </div>

          {/* Acciones */}
          <div className="flex shrink-0 items-center gap-2 sm:gap-3 lg:gap-4">
            <ThemeToggle />

            <span className="hidden cursor-pointer whitespace-nowrap text-[13px] text-text-secondary transition-colors hover:text-text-primary lg:block">
              Soporte
            </span>

            <div className="hidden w-40 rounded-md border border-border bg-surface-secondary px-3.5 py-1.5 text-xs text-text-muted xl:block">
              Buscar lote...
            </div>

            <div className="hidden items-center gap-2 whitespace-nowrap rounded-full border border-border bg-surface-secondary px-3 py-1.5 text-xs font-semibold text-text-primary sm:flex">
              <span className="size-[7px] rounded-full bg-brand shadow-[0_0_8px_var(--brand)]" />
              Pujas 3
            </div>

            {/* Perfil */}
            <div className="relative">
              <button
                type="button"
                onClick={toggleProfile}
                aria-label="Abrir menú de cuenta"
                aria-expanded={isProfileOpen}
                className={`flex size-9 shrink-0 items-center justify-center rounded-full border text-[11px] font-bold transition-colors ${
                  isProfileOpen
                    ? 'border-brand bg-brand/10 text-brand'
                    : 'border-border bg-surface-secondary text-text-primary hover:border-brand/50'
                }`}
              >
                {session ? avatarLabel : <UserRound className="size-4" />}
              </button>

              {isProfileOpen && (
                <div className="absolute right-0 top-full z-[60] mt-3 w-[min(360px,calc(100vw-24px))] rounded-2xl border border-border bg-surface p-4 shadow-2xl sm:p-5">
                  {loading ? (
                    <div className="py-8 text-center">
                      <div className="mx-auto mb-3 size-6 animate-spin rounded-full border-2 border-brand/20 border-t-brand" />
                      <p className="text-sm font-semibold text-text-primary">
                        Preparando Puchale+
                      </p>
                      <p className="mt-1 text-xs text-text-secondary">
                        Comprobando tu sesión...
                      </p>
                    </div>
                  ) : (
                    <AuthCard
                      session={session}
                      error={error}
                      onSignIn={signInWithGoogle}
                      onSignOut={handleSignOut}
                    />
                  )}
                </div>
              )}
            </div>
          </div>
        </div>
      </nav>

      {/* Navegación inferior móvil */}
      <nav
        aria-label="Navegación principal móvil"
        className="fixed inset-x-0 bottom-0 z-50 border-t border-border bg-surface/95 pb-[env(safe-area-inset-bottom)] shadow-[0_-4px_20px_rgba(0,0,0,0.08)] backdrop-blur-xl lg:hidden"
      >
        <div className="mx-auto flex h-[64px] max-w-lg items-stretch justify-around px-2">
          {MOBILE_LINKS.map(({ to, label, icon: Icon, end }) => (
            <NavLink key={label} to={to} end={end} className={mobileLinkClass}>
              <Icon className="size-[21px]" strokeWidth={2} />
              <span className="text-[10px] font-medium">{label}</span>
            </NavLink>
          ))}

          <button
            type="button"
            onClick={toggleProfile}
            aria-label="Abrir perfil"
            aria-expanded={isProfileOpen}
            className={`flex min-w-0 flex-1 flex-col items-center justify-center gap-1 py-2 transition-colors ${
              isProfileOpen ? ACTIVE : INACTIVE
            }`}
          >
            {session ? (
              <span className="flex size-[22px] items-center justify-center rounded-full border border-current text-[9px] font-bold">
                {avatarLabel}
              </span>
            ) : (
              <UserRound className="size-[21px]" strokeWidth={2} />
            )}
            <span className="text-[10px] font-medium">Perfil</span>
          </button>
        </div>
      </nav>
    </>
  )
}

export default Navbar