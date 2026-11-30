
import { useState } from 'react'
import { Link, NavLink } from 'react-router-dom'
import { ChevronDown, UserRound } from 'lucide-react'

import ThemeToggle from './ThemeToggle'
import AuthCard from '../auth/AuthCard'
import { useAuth } from '../../features/auth/hooks/useAuth'
import puchaleIcon from '../../images/puchale-icon.png'

function Navbar() {
  const [isProfileOpen, setIsProfileOpen] = useState(false)

  const {
    session,
    loading,
    error,
    signInWithGoogle,
    signOut,
  } = useAuth()

  const navLinkClass = ({ isActive }: { isActive: boolean }) =>
    `whitespace-nowrap text-[13px] font-medium transition-colors ${
      isActive
        ? 'text-brand'
        : 'text-text-secondary hover:text-text-primary'
    }`

  const avatarLabel = session?.user.email
    ? session.user.email.slice(0, 2).toUpperCase()
    : 'ME'

  const handleSignOut = () => {
    setIsProfileOpen(false)
    void signOut()
  }

  return (
    <nav className="sticky top-0 z-50 w-full border-b border-border bg-surface">
      <div className="mx-auto flex min-h-[72px] w-full max-w-[1600px] items-center justify-between gap-3 px-3 sm:px-6 lg:px-8">

        {/* Logo y navegación principal */}
        <div className="flex min-w-0 items-center gap-6 xl:gap-10">
          <Link
            to="/"
            aria-label="Puchale+ inicio"
            className="group flex shrink-0 items-center"
          >
            <img
              src={puchaleIcon}
              alt="Puchale+"
              className="h-12 w-auto max-w-[200px] object-contain transition-transform duration-200 group-hover:scale-105 sm:h-14 sm:max-w-[260px]"
            />
          </Link>

          {/* Enlaces: escritorio */}
          <div className="hidden items-center gap-5 lg:flex">
            <NavLink to="/subastas" className={navLinkClass}>
              Subastas
            </NavLink>

            <NavLink to="/catalogo" className={navLinkClass}>
              Catálogo
            </NavLink>

            <NavLink to="/productos" end className={navLinkClass}>
              Mis productos
            </NavLink>

            <Link
              to="/subastas"
              className="whitespace-nowrap text-[13px] font-medium text-text-secondary transition-colors hover:text-text-primary"
            >
              Categorías
            </Link>

            <Link
              to="/subastas"
              className="whitespace-nowrap text-[13px] font-medium text-text-secondary transition-colors hover:text-text-primary"
            >
              Próximos Lotes
            </Link>
          </div>
        </div>

        {/* Acciones */}
        <div className="flex shrink-0 items-center gap-2 sm:gap-3 lg:gap-4">
          <ThemeToggle />

          <span className="hidden cursor-pointer whitespace-nowrap text-[13px] text-text-secondary transition-colors hover:text-text-primary lg:block">
            Soporte
          </span>

          {/* Buscador */}
          <div className="hidden w-40 rounded-md border border-border bg-surface-secondary px-3.5 py-1.5 text-xs text-text-muted xl:block">
            Buscar lote...
          </div>

          {/* Pujas */}
          <div className="hidden items-center gap-2 whitespace-nowrap rounded-full border border-border bg-surface-secondary px-3 py-1.5 text-xs font-semibold text-text-primary sm:flex">
            <span className="size-[7px] rounded-full bg-brand shadow-[0_0_8px_var(--brand)]" />
            Pujas 3
          </div>

          {/* Avatar y menú de cuenta */}
          <div className="relative">
            <button
              type="button"
              onClick={() => setIsProfileOpen((previous) => !previous)}
              aria-label="Abrir menú de cuenta"
              aria-expanded={isProfileOpen}
              className={`flex size-9 shrink-0 items-center justify-center gap-1 rounded-full border text-[11px] font-bold transition-colors ${
                isProfileOpen
                  ? 'border-brand bg-brand/10 text-brand'
                  : 'border-border bg-surface-secondary text-text-primary hover:border-brand/50'
              }`}
            >
              {session ? (
                avatarLabel
              ) : (
                <UserRound className="size-4" />
              )}
            </button>

            {/* Panel desplegable */}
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
  )
}

export default Navbar
