import juego.*

class Fondo {
    var property position = game.at(0, 0)
    method image()
}
object pantallaInicioVisual inherits Fondo{
    override method image() = "inicio3.png"
}

object menuJugadoresVisual inherits Fondo {
    override method image() = "fondoSeleccionJugadores.png"
}

object menuAvataresVisual inherits Fondo {
    override method image() = "fondoSeleccionAvatares.png"
}

object menuPuntajeVisual inherits Fondo {
    override method image() = "fondoSeleccionPuntaje.png"
}

object fondoVisual inherits Fondo {
    override method image() = "fondoVisual2.png"
}

object tutorialDeTeclas inherits Fondo {
    override method image() = "fondoTutorialTeclas2.png"
}

object fondoFinPartida inherits Fondo {
    override method image() = "fondoGanador4.png"
}

object indicadorTurno {
    method position() {
        // Se ubica un casillero a la derecha del jugador que tiene el turno actual
        return elPreso.jugadorActual().position().right(1)
    }
    method image() = "indicador-turno2.png"
}

object vistaAvatar {
  const juego = elPreso
  var property position = game.at(5,6)
  method image() = "avatarGrande-" + juego.avatarEnSeleccion() + ".png"
}

object ganadorVisual {
    var property position = game.at(5,7)
    var property ganador = null

    method image() = "avatarGrande-" + ganador.avatar() + ".png"
}

object avisoTirarDados {
  var property position = game.at(5,1)
  method image() = "probando.png" 
}
object avisoOvertime{
    var property position = game.at(0,0)
    method image() = "muertesubita.png"
}