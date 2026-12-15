import wollok.game.*
import elementos.*
import estados.*

class Jugador {
  var puntaje = 0
  var property limitePuntaje
  var property estadoRonda = rondaEnProceso 
  var property position
  var property numero
  const tablero
  const marcador
  var property avatar
  const selector

  method mostrarTablero() = tablero.mostrar()

  method terminoRonda() {
    estadoRonda = rondaEnProceso
  }

  method estaEnJuego() =  not estadoRonda.rondaTerminada()

  method selector() = selector   

  method puntaje() = puntaje

  method reiniciarPuntaje(){
    puntaje = 0
    self.mostrarPuntaje()
  }
  
  method sumarPuntos(puntos) {
    puntaje = puntaje + puntos
    self.mostrarPuntaje()
  }

  method restar10() {
    puntaje = (puntaje - 10).max(0)
    self.mostrarPuntaje()
  }

  method mostrarPuntaje() {
    marcador.mostrar(puntaje)
  }
  
  method estaEliminado() = puntaje >= limitePuntaje
  
  method image() = "avatar-" + avatar + ".png"
  
  method tablero() = tablero

  method indicarSuTurno() {
    return "Es tu turno jugador nro " + numero + ", tira los dados!"
  }

  method tieneJugadaEnTablero() {
    return tablero.hayJugadaPosible()
  }

  method confirmarJugadaTablero() {
    tablero.confirmarJugada(self)
  }

  method terminarParticipacion() {
    tablero.sumarPuntos(self)
    if (tablero.cadaCeldaEstaCerrada()) {
        self.restar10()
    }
    dados.habilitarJugadaDado()
    estadoRonda = rondaTerminada
    self.evaluarSiEstaEliminado()
  }

  method evaluarSiEstaEliminado() {
    if(self.estaEliminado()) game.say(self, "Oh no, me eliminaron de la partida :(")
  }

  method yaNoHayJugadasEnTablero() = tablero.yaNoHayJugadas()

  method elegirCeldasEnTablero(selectorJugador,puntajeDados) {
    tablero.elegir(selectorJugador,puntajeDados)
  }

  method cancelarJugadaDeTablero() {
    tablero.cancelarSeleccion()
  }
}


