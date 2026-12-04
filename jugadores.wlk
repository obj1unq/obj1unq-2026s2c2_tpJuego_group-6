import wollok.game.*
import elementos.*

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
    return "Es tu turno jugador nro " + numero + ", toca G Para tirar los dados"
  }

  method tieneJugadaEnTablero() {
    return tablero.hayJugadaPosible()
  }

  method confirmarJugadaTablero() {
    tablero.confirmarJugada(self)
  }

  method terminarParticipacion() {
    if(not self.estaEnJuego()) {
    tablero.sumarPuntos(self)
    if (tablero.cadaCeldaEstaCerrada()) {
        self.restar10()
    }
    tablero.deshabilitarJugada()
    dados.habilitarJugadaDado()
    estadoRonda = rondaTerminada
    }
  }

  method habilitarJugadaTablero() {
    tablero.habilitarJugada()
  }

  method yaNoHayJugadasEnTablero() = tablero.yaNoHayJugadas()

  method elegirCeldasEnTablero(selectorJugador,puntajeDados) {
    tablero.elegir(selectorJugador,puntajeDados)
  }

  method cancelarJugadaDeTablero() {
    tablero.cancelarSeleccion()
    tablero.habilitarJugada()
  }

  
}

object rondaEnProceso { //capaz el nombre no es tan feliz para el estado del jugador
  method rondaTerminada() = false
}

object rondaTerminada { //capaz el nombre no es tan feliz para el estado del jugador
  method rondaTerminada() = true
}


