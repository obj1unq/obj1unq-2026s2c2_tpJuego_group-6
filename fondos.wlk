import juego.*

class Fondo {
    var property position = game.at(-1, 0)
    method image()
}
object pantallaInicioVisual inherits Fondo{
    //override method image() = "pantalla-inicio.png"
    override method image() = "fondoinicio2.png"
}

object menuJugadoresVisual inherits Fondo {
    override method image() = "menuVisualJugadores.png"
}

object menuAvataresVisual inherits Fondo {
    override method image() = "menuVisualAvatares.png"
}

object menuPuntajeVisual inherits Fondo {
    override method image() = "menuVisualPuntaje.png"
}

object fondoVisual inherits Fondo {
    override method image() = "prisionfondo.png"
}

object tutorialDeTeclas inherits Fondo {
    override method image() = "teclasTutorial.png"
}

object fondoFinPartida inherits Fondo {
    override method image() = "fondoGanador.png"
}

object indicadorTurno {
    method position() {
        // Se ubica un casillero arriba del jugador que tiene el turno actual
        return elPreso.jugadorActual().position().right(1)
    }
    method image() = "indicador-turno2.png"
}

object vistaAvatar {
  const juego = elPreso
  var property position = game.at(7,4)
  method image() = "avatarGrande-" + juego.avatarEnSeleccion() + ".png"
}

object ganadorVisual {
    var property position = game.at(6,4)
    var property ganador = null

    method image() = "avatarGrande-" + ganador.avatar() + ".png"
}

object avisoTirarDados {
  var property position = game.at(5,1)
  method image() = "probando.png" 
}