import type { Auction } from '../types/auction'

const inMs = (ms: number) => new Date(Date.now() + ms).toISOString()
const H = 3_600_000

export const featuredAuctions: Auction[] = [
  { id: '1', title: 'Reloj vintage cronógrafo', category: 'Relojes', currentBid: 4200, bidsCount: 18, endsAt: inMs(2 * H) },
  { id: '2', title: 'Guitarra acústica 1978', category: 'Música', currentBid: 8500, bidsCount: 31, endsAt: inMs(5 * H) },
  { id: '3', title: 'Cámara analógica Leica', category: 'Fotografía', currentBid: 12900, bidsCount: 44, endsAt: inMs(26 * H) },
  { id: '4', title: 'Tenis edición limitada', category: 'Moda', currentBid: 3100, bidsCount: 12, endsAt: inMs(48 * H) },
]

export const categories = ['Relojes', 'Música', 'Fotografía', 'Moda', 'Arte', 'Tecnología', 'Coleccionables']