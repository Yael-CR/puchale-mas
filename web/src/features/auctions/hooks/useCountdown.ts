import { useEffect, useState } from 'react'

const remainingMs = (endsAt: string) => Math.max(0, new Date(endsAt).getTime() - Date.now())

export function useCountdown(endsAt: string) {
  const [ms, setMs] = useState(() => remainingMs(endsAt))

  useEffect(() => {
    const id = setInterval(() => setMs(remainingMs(endsAt)), 1000)
    return () => clearInterval(id)
  }, [endsAt])

  const totalSeconds = Math.floor(ms / 1000)
  const days = Math.floor(totalSeconds / 86400)
  const hours = Math.floor((totalSeconds % 86400) / 3600)
  const minutes = Math.floor((totalSeconds % 3600) / 60)
  const seconds = totalSeconds % 60
  const pad = (n: number) => String(n).padStart(2, '0')

  return {
    ended: ms === 0,
    urgent: ms > 0 && ms < 3_600_000,
    label: days > 0 ? `${days}d ${pad(hours)}h` : `${pad(hours)}:${pad(minutes)}:${pad(seconds)}`,
  }
}