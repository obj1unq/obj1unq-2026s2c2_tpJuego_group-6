import juego.*
import elementos.*
object configuracion {
    const juego = elPreso
    method configEscenario() {
        game.title("El Preso")
        game.height(15) //altura 15 x 64 = 960
        game.width(13) //ancho 13 x 64 = 832
        game.cellSize(64)
  }
  
  method configControles() {
        // Controles de menú
        keyboard.enter().onPressDo({ juego.presionarEnter() }) //para iniciar el juego
        keyboard.up().onPressDo({ juego.presionarArriba() })
        keyboard.down().onPressDo({ juego.presionarAbajo() })

        keyboard.num(1).onPressDo({juego.presionar1()}) //para instrucciones de las teclas
        keyboard.num(2).onPressDo({juego.presionar2()}) //volver al menu
  
        // Controles dentro del juego
        keyboard.right().onPressDo({ juego.moverDerecha() })
        keyboard.left().onPressDo({ juego.moverIzquierda() })
        keyboard.space().onPressDo({ juego.presionarEspacio() })
        keyboard.g().onPressDo({ juego.presionarG() })
        //keyboard.p().onPressDo({ juego.presionarP() }) //CONFIRMAR JUGADA PASA A SER EL ENTER
        keyboard.backspace().onPressDo({ juego.presionarDelete() }) //CANCELAR JUGADA PASA DE TECLA C A DELETE
  }
}