import fondos.*
import elementos.*

//-------------------------------------
//ESTADOS DEL TABLERO
//-------------------------------------

object tableroEligiendo {
    method puedeElegir() {
      return true
    }

    method avanzarEstado(tableroT) {
      tableroT.estadoEleccion(tableroUsado)
    }
}

object tableroUsado {
    method puedeElegir() {
      return false
    }

    method avanzarEstado(tableroT) {
      tableroT.estadoEleccion(tableroEligiendo)
    }
} 

//-------------------------------------
//ESTADOS DE LA CELDA
//-------------------------------------
object celdaCerrada {
    method alternarEstado() {
      return celdaAbierta
    }

    method tieneReja() {
      return true
    }

    method posicionReja(position) {
      return position
    }

    // method mostrar(reja) {
    //   if(self.tieneReja()){
    //     game.addVisual(reja)
    //   }
    // }
}

object celdaAbierta {
    method alternarEstado() {
      return celdaCerrada
    }

    method tieneReja() {
      return false
    }

    method posicionReja(position) {
      return position.up(1)
    }

    // method mostrar(reja) {
    //   if(not self.tieneReja()){
    //     game.removeVisual(reja)
    //   }
    // }
}

//-------------------------------------
//ESTADOS DEL DADO
//-------------------------------------

object dadoDisponible {

   method puedeTirar(){
    return true
   }
   method habilitar(dados){}
}
object dadoUsado {

   method puedeTirar(){
    return false
   }
  
  method habilitar(dados){dados.mostrarAviso()}
}

//-------------------------------------
//ESTADOS DEL JUEGO
//-------------------------------------

class EstadoJuego {
    method visuales() = []
    method limpiarVisuales() {self.visuales().forEach({v => game.removeVisual(v)})}
    method mostrarVisuales() {self.visuales().forEach({v => game.addVisual(v)})}
    method siguienteEstado(juego) //abstracto
    method presionarEnter(juego){}
    method presionar1(juego){}
    method presionar2(juego) {juego.resetear()}
    method presionarArriba(juego){}
    method presionarAbajo(juego){}
    method presionarDerecha(juego){}   //prefiero con arriba y abajo pero como quieras
    method presionarIzquierda(juego){} 
    method presionarEspacio(juego){}
    method presionarG(juego){}
    method presionarDelete(juego){}  
}

object tutorialTeclas  inherits EstadoJuego{
    override method visuales() {
      return [tutorialDeTeclas]
    }
    
    override method siguienteEstado(juego){}//no hace nada
  
    override method presionar2(juego) {
      juego.avanzarEstado(inicio)
    }
}
object inicio inherits EstadoJuego {
    override method visuales() {
      return [pantallaInicioVisual]
    }

   override method siguienteEstado(juego) {
     juego.avanzarEstado(seleccionJugadores)
     juego.marcadorMenu().mostrar(juego.cantidadJugadoresSeleccionada())
   }

   override method presionarEnter(juego) {
     self.siguienteEstado(juego)
   }

   override method presionar1(juego) {
     juego.avanzarEstado(tutorialTeclas)
   }
}

object seleccionJugadores inherits EstadoJuego {
    override method visuales() {
      return [menuJugadoresVisual]
    }
    
    override method siguienteEstado(juego) {
      juego.marcadorMenu().limpiar()
      juego.iniciarSeleccionAvatar()
      juego.avanzarEstado(seleccionAvatares)
      //juego.marcadorMenu().mostrar(juego.jugadorEligiendo())
   }

    method cantidadDeJugadoresAJugar(cantJugadores) = if (cantJugadores < 4) cantJugadores + 1 else cantJugadores

    method cantidadJugadoresASacar(cantJugadores) = if (cantJugadores > 2) cantJugadores - 1 else cantJugadores

    override method presionarArriba(juego) {
        juego.incrementarJugadores()
    }

    override method presionarAbajo(juego) {
        juego.decrementarJugadores()
    }

    override method presionarEnter(juego) {
     self.siguienteEstado(juego)
   }
}

object seleccionAvatares inherits EstadoJuego{ //COMPLETAR
    override method visuales() {
      return [menuAvataresVisual,vistaAvatar]
    }
    
    override method siguienteEstado(juego){
      juego.confirmarAvatar()
      if(juego.todosEligieronAvatar()){
        juego.avanzarEstado(seleccionPuntaje)
        juego.marcadorMenu().mostrar(juego.puntajeLimiteSeleccionado())
      } //else {
        // juego.marcadorMenu().mostrar(juego.jugadorEligiendo())
        // }
    }

    override method presionarArriba(juego){juego.moverAvatar(1)}
    override method presionarAbajo(juego){juego.moverAvatar(-1)}
    
    override method presionarEnter(juego) {
     self.siguienteEstado(juego)
   }
}

object seleccionPuntaje inherits EstadoJuego{
    override method visuales() {
      return [menuPuntajeVisual]
    }
    
    override method siguienteEstado(juego) {
     juego.avanzarEstado(jugando)
     juego.comenzarPartidaRealV2()
   }

    method siguientePuntaje(indiceP,puntajeD) = (indiceP + 1) % puntajeD.size()

    method anteriorPuntaje(indiceP,puntajeD) = (indiceP - 1 + puntajeD.size()) % puntajeD.size()

    override method presionarArriba(juego) {
        juego.moverAsiguientePuntaje()
    }

    override method presionarAbajo(juego) {
        juego.moverAnteriorPuntaje()
    }

    override method presionarEnter(juego) {
     self.siguienteEstado(juego)
   }
}


object jugando inherits EstadoJuego {
    override method visuales() {
      return [fondoVisual]
    }

    override method siguienteEstado(juego) {
        juego.avanzarEstado(self)
    }

    override method presionarEspacio(juego) {
        juego.elegirCelda()
    }

    override method presionarG(juego) {
        juego.tirarDados()
    }

    override method presionarEnter(juego) {
        juego.confirmarJugada() 
    }

    override method presionarDelete(juego) {
        juego.cancelarJugada()
    }

    override method presionarDerecha(juego) {
        juego.selectorActual().moverDerecha()
    }

    override method presionarIzquierda(juego) {
        juego.selectorActual().moverIzquierda()
    }  
}

object finPartida inherits EstadoJuego { 
    override method visuales() {
      return [fondoFinPartida,ganadorVisual]
    }
    
    override method siguienteEstado(juego) {
      juego.marcadorMenu().limpiar()
      game.clear()
      juego.avanzarEstado(self)
      juego.marcadorGanador().mostrar(ganadorVisual.ganador().numero())
      //game.schedule(5000, {game.stop()})
    }

    override method presionar2(juego) {} //no hace nada
}

