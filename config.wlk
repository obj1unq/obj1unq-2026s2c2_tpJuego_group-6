import juego.*
import elementos.*
object configuracion {
    const juego = elPreso
    //const selector = selectorCeldas
    method configEscenario() {
        game.title("El Preso")
        game.height(11)
        game.width(14)
        game.cellSize(64)
  }
  
  method configControles() {
        // Controles de menú
        keyboard.enter().onPressDo({ juego.presionarEnter() })
        keyboard.up().onPressDo({ juego.presionarArriba() })
        keyboard.down().onPressDo({ juego.presionarAbajo() })

        keyboard.num(1).onPressDo({juego.presionar1()}) //para iniciar el juego
        keyboard.num(2).onPressDo({juego.presionar2()}) //para instrucciones de las teclas
        keyboard.num(3).onPressDo({juego.presionar3()}) //volver al menu
  
        // Controles dentro del juego
        keyboard.right().onPressDo({ juego.moverDerecha(elPreso.selectorActual()) })
        keyboard.left().onPressDo({ juego.moverIzquierda(elPreso.selectorActual()) })
        keyboard.space().onPressDo({ juego.presionarEspacio(elPreso.selectorActual()) })
        keyboard.g().onPressDo({ juego.presionarG() })
        //keyboard.p().onPressDo({ juego.presionarP() }) //CONFIRMAR JUGADA PASA A SER EL ENTER
        keyboard.backspace().onPressDo({ juego.presionarDelete() }) //CANCELAR JUGADA PASA DE TECLA C A DELETE
  }
}