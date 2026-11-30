import { useEffect, useRef, useState } from 'react'
import { Link } from 'react-router-dom'
import type { User } from '@supabase/supabase-js'
import { useAuth } from '../../features/auth/hooks/useAuth'
import { AuthDiagnostics } from '../../features/dev-tools/components/AuthDiagnostics'

function getDisplayName(user: User) {
  return (user.user_metadata?.full_name as string | undefined) ?? user.email ?? 'Usuario'
}

function getInitials(user: User) {
  return getDisplayName(user)
    .split(/[\s@.]+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase())
    .join('')
}

const menuItemClass =
  'block w-full rounded-lg px-3 py-2 text-left text-[13px] text-text-secondary transition-colors hover:bg-surface-secondary hover:text-text-primary'

export default function UserMenu() {
  const { session, loading, error, signInWithGoogle, signOut } = useAuth()
  const [open, setOpen] = useState(false)
  const ref = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (!open) return

    const onClick = (e: MouseEvent) => {
      if (!ref.current?.contains(e.target as Node)) setOpen(false)
    }
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setOpen(false)
    }

    document.addEventListener('mousedown', onClick)
    document.addEventListener('keydown', onKey)
    return () => {
      document.removeEventListener('mousedown', onClick)
      document.removeEventListener('keydown', onKey)
    }
  }, [open])

  if (loading) {
    return <div className="size-8 animate-pulse rounded-full bg-surface-secondary" />
  }

  const user = session?.user
  const avatarUrl = user?.user_metadata?.avatar_url as string | undefined

  return (
    <div ref={ref} className="relative">
      <button
        type="button"
        onClick={() => setOpen((v) => !v)}
        aria-haspopup="menu"
        aria-expanded={open}
        aria-label={user ? 'Menú de usuario' : 'Iniciar sesión'}
        className="grid size-8 place-items-center overflow-hidden rounded-full border border-border bg-surface-secondary text-[11px] font-bold text-text-primary transition-colors hover:border-brand"
      >
        {user ? (
          avatarUrl ? (
            <img src={avatarUrl} alt="" referrerPolicy="no-referrer" className="size-full object-cover" />
          ) : (
            getInitials(user)
          )
        ) : (
          <span aria-hidden>👤</span>
        )}
      </button>

      {open && (
        <div
          role="menu"
          className="absolute right-0 mt-2 w-72 rounded-xl border border-border bg-surface p-2 shadow-[0_20px_50px_rgba(0,0,0,0.5)]"
        >
          {user ? (
            <>
              <div className="border-b border-border px-3 pt-2 pb-3">
                <p className="truncate text-[13px] font-semibold text-text-primary">
                  {getDisplayName(user)}
                </p>
                <p className="truncate text-xs text-text-muted">{user.email}</p>
              </div>

              <div className="py-2">
                <Link to="/productos" onClick={() => setOpen(false)} className={menuItemClass}>
                  Mis productos
                </Link>
                <Link to="/subastas" onClick={() => setOpen(false)} className={menuItemClass}>
                  Mis pujas
                </Link>
              </div>

              {import.meta.env.DEV && (
                <div className="mb-2 rounded-lg border border-border bg-background p-3 text-xs text-text-primary">
                  <AuthDiagnostics session={session} />
                </div>
              )}

              <button
                type="button"
                onClick={() => {
                  setOpen(false)
                  signOut()
                }}
                className={`${menuItemClass} border-t border-border`}
              >
                Cerrar sesión
              </button>
            </>
          ) : (
            <div className="p-2">
              <p className="mb-3 text-sm font-bold text-text-primary">Entra a Puchale+</p>

              <button
                type="button"
                onClick={signInWithGoogle}
                className="flex min-h-11 w-full items-center gap-3 rounded-lg border border-border bg-surface-secondary px-3 text-[13px] font-semibold text-text-primary transition-colors hover:border-brand"
              >
                <span className="text-base font-bold text-brand">G</span>
                Continuar con Google
                <span className="ml-auto text-brand">→</span>
              </button>

              <p className="mt-3 text-[11px] text-text-muted">
                Accede de forma segura con tu cuenta verificada de Google.
              </p>

              {error && (
                <div
                  role="alert"
                  className="mt-3 rounded-lg border border-danger/30 bg-danger/10 p-2.5 text-xs text-danger"
                >
                  <strong>Error de autenticación</strong>
                  <p className="mt-0.5">{error}</p>
                </div>
              )}
            </div>
          )}
        </div>
      )}
    </div>
  )
}