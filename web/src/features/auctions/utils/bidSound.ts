
const biddingAudio = new Audio('/sounds/pujando.wav')
const acceptedAudio = new Audio('/sounds/aceptado.wav')

biddingAudio.preload = 'auto'
acceptedAudio.preload = 'auto'

function playAudio(audio: HTMLAudioElement) {
  audio.pause()
  audio.currentTime = 0

  void audio.play().catch(() => {
    // El audio no debe interferir con el flujo de la puja.
  })
}

export function playBiddingSound() {
  playAudio(biddingAudio)
}

export function playAcceptedSound() {
  playAudio(acceptedAudio)
}
