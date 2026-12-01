import mainJuego.*
import wollok.game.*
import jugadores.*
import tablero.*
import elementos.*
import estados.*
import fondos.*
import config.*

class Ronda {
    var property fase = esperandoTirada
    const participantes
    var indiceTurno = 0

    method participantes() = participantes 

    method jugadorActual() {
        return participantes.get(indiceTurno)
    }

    method jugadoresActivos() = participantes.filter({ jugador => not jugador.estaEliminado() })

    method hayJugadoresEnJuego() = participantes.any({j => j.estaEnJuego()})

    //method estaEnJuego(jugador) = participantes.contains(jugador) and not jugador.terminoRonda()

    method pasarTurno() {
        if (self.hayJugadoresEnJuego()) {
            indiceTurno = (indiceTurno + 1) % participantes.size()
            self.saltearQuienNoJuega()
            fase = esperandoTirada
            game.say(self.jugadorActual(), self.jugadorActual().indicarSuTurno()) //INDICA EN PANTALLA CUANDO ES EL TURNO DEL JUGADOR ACTUAL
            participantes.forEach({p => p.selector().reiniciarN()})
        }// else {
         //  elPreso.terminarRonda() //doble conocimiento, arreglar urgente
         //}
    }

    // method pasarTurno() {
    //      self.validarSiHayJugadoresEnJuego()
    //      indiceTurno = (indiceTurno + 1) % participantes.size()
    //      self.saltearQuienNoJuega()
    //      fase = esperandoTirada
    //      game.say(self.jugadorActual(), self.jugadorActual().indicarSuTurno()) //INDICA EN PANTALLA CUANDO ES EL TURNO DEL JUGADOR ACTUAL
    //      elPreso.reacomodarSelector()
    // }

    // method validarSiHayJugadoresEnJuego() {
    //     if(not self.hayJugadoresEnJuego()) {
    //         self.error("no hay jugadores en juego")
    //     }
    // } 

    method saltearQuienNoJuega() {
        if (not self.jugadorActual().estaEnJuego()) {
            indiceTurno = (indiceTurno + 1) % participantes.size()
            self.saltearQuienNoJuega()
        }
    }

    method tirarDados() {
      fase.tirarDados(self)
    }

    method elegirCelda(selector) {
      fase.elegirCelda(self,selector)
    }

    method confirmarJugada() {
      fase.confirmarJugada(self)
    }

    method cancelarJugada() {
      fase.cancelarJugada(self)
    }


}

object esperandoTirada {
    method tirarDados(ronda) {
        const jugador = ronda.jugadorActual()
        dados.tirar()
        jugador.tablero().habilitarJugada()
        if(jugador.tieneJugadaEnTablero()) {
            ronda.fase(eligiendoJugada)
        } else {
            jugador.terminarParticipacion()
            ronda.pasarTurno()
        }
    } 

    method elegirCelda(ronda,selector) {
        const tablero = ronda.jugadorActual().tablero()
        tablero.elegir(selector,dados.puntaje())
    }
    method confirmarJugada(ronda) {}
    method cancelarJugada(ronda) {}
}

object eligiendoJugada {

    method elegirCelda(ronda,selector) {
        const tablero = ronda.jugadorActual().tablero()
        tablero.elegir(selector,dados.puntaje())
    }

    method confirmarJugada(ronda) {
      const jugador = ronda.jugadorActual()
      jugador.confirmarJugadaTablero()
      if(jugador.tablero().yaNoHayJugadas()){ //yaNoHayJugadasEnTablero()
        jugador.terminarParticipacion()
      }
      ronda.pasarTurno()
    }

    method cancelarJugada(ronda) {
        const tablero = ronda.jugadorActual().tablero()
        tablero.cancelarSeleccion()
        tablero.habilitarJugada()
    }

    method tirarDados(ronda) {} 

}

object elPreso {
    var property estado = inicio // "INICIO", "SELECCION_JUGADORES", "SELECCION_AVATARES", "SELECCION_PUNTAJE", "JUGANDO"

    const property jugadores = []
    //var indiceTurno = 0
    var participantesRonda = []

    const avataresLibres = []
    const property avataresElegidos = []
    var indiceAvatar = 0

    var cantidadJugadoresSeleccionada = 2
    var puntajeLimiteSeleccionado = 50
    const puntajesDisponibles = [50, 100, 150]
    var indicePuntaje = 0
    const property marcadorMenu = new Marcador(x = 9, y = 7)
    const property marcadorGanador = new Marcador(x = 8, y = 3)
    //const posicionesTableros = [game.at(1,3), game.at(1,5), game.at(1,7), game.at(1,9)]
    //const posicionesJugadores = [game.at(10, 3), game.at(10, 5), game.at(10, 7), game.at(10, 9)]
    var ronda = null
    
    method posicionesTableros() {
      return [game.at(1,3), game.at(1,5), game.at(1,7), game.at(1,9)]
    }

    method posicionesJugadores() {
      return [game.at(10, 3), game.at(10, 5), game.at(10, 7), game.at(10, 9)]
    }


    method empezarJuego() {
      configuracion.configEscenario()
      configuracion.configControles()
      game.addVisual(pantallaInicioVisual)
      game.start()
    }

    method cantidadJugadoresSeleccionada(_cantidadJugadoresSeleccionada) { //para caso test
      cantidadJugadoresSeleccionada = _cantidadJugadoresSeleccionada
    }

    method cantidadJugadoresSeleccionada() = cantidadJugadoresSeleccionada
    method puntajeLimiteSeleccionado() = puntajeLimiteSeleccionado

    method avatarEnSeleccion() = avataresLibres.get(indiceAvatar)
    method jugadorEligiendo() = avataresElegidos.size() + 1


    method iniciarSeleccionAvatar(){
        avataresLibres.clear()
        avataresLibres.addAll([1,2,3,4,5,6,7,8])
        avataresElegidos.clear()
        indiceAvatar = 0
    }
    
    method esAvatarElegido(avatar) = avataresElegidos.contains(avatar)

    method validarAvatarLibre(avatar){
        if(self.esAvatarElegido(avatar)){
            self.error("Este avatar ya fue elegido")
        }
    }

    method moverAvatar(avatar){
        indiceAvatar = (indiceAvatar + avatar + avataresLibres.size()) % avataresLibres.size()
    }
    
    method confirmarAvatar(){
        const elegido = self.avatarEnSeleccion()
        self.validarAvatarLibre(elegido)
        avataresElegidos.add(elegido)
        avataresLibres.remove(elegido)
        indiceAvatar = 0
    }

    method todosEligieronAvatar()= avataresElegidos.size() == cantidadJugadoresSeleccionada

    method presionarEnter() { //AVANZA A LOS SIGUIENTE ESTADOS DEL JUEGO
      estado.presionarEnter(self)
    }

    method avanzarEstado() {
      estado.siguienteEstado(self)
    }

    method presionar1() {
      estado.presionar1(self)
    }

    method presionar2() {
      estado.presionar2(self)
    }

    method presionar3() {
      estado.presionar3(self)
    }

    method resetear() {
      marcadorMenu.limpiar()
      marcadorGanador.limpiar()
      game.clear()
      self.resetearAtributos()
      configuracion.configControles() //habilito devuelta los controles por clear()
      estado = inicio
      game.addVisual(pantallaInicioVisual)
    }

    method resetearAtributos() { //reseteo todos los atributos
      jugadores.clear()
      participantesRonda = []
      //indiceTurno = 0
      avataresLibres.clear()
      avataresElegidos.clear()
      indiceAvatar = 0
      cantidadJugadoresSeleccionada = 2
      indicePuntaje = 0
      puntajeLimiteSeleccionado = 50
      dados.estadoDado(habilitado) //habilita de nuevo el dado      
    }

    method incrementarJugadores() {
        cantidadJugadoresSeleccionada = estado.cantidadDeJugadoresAJugar(cantidadJugadoresSeleccionada)
        marcadorMenu.mostrar(cantidadJugadoresSeleccionada)
    }

    method decrementarJugadores() {
        cantidadJugadoresSeleccionada = estado.cantidadJugadoresASacar(cantidadJugadoresSeleccionada)
        marcadorMenu.mostrar(cantidadJugadoresSeleccionada)
    }

    method moverAsiguientePuntaje() {
        indicePuntaje = estado.siguientePuntaje(indicePuntaje, puntajesDisponibles)
        puntajeLimiteSeleccionado = puntajesDisponibles.get(indicePuntaje)
        marcadorMenu.mostrar(puntajeLimiteSeleccionado)
    }

    method moverAnteriorPuntaje() {
        indicePuntaje = estado.anteriorPuntaje(indicePuntaje, puntajesDisponibles)
        puntajeLimiteSeleccionado = puntajesDisponibles.get(indicePuntaje)
        marcadorMenu.mostrar(puntajeLimiteSeleccionado)
    }

    method comenzarPartidaRealV2() {
        marcadorMenu.limpiar()
        self.crearJugadores()
        self.mostrarJugadores()
        estado = jugando
        dados.mostrar()
        game.addVisual(indicadorTurno)
        self.empezarRonda(jugadores)
    }

    method crearJugadores() {
        jugadores.addAll((1..cantidadJugadoresSeleccionada).map({i => self.crearJugador(i)}))
    }

    method crearJugador(indice) {
      const pos = self.posicionesJugadores().get(indice - 1)
      const t = new Tablero(posicionInicial = self.posicionesTableros().get(indice - 1))
      const m = new Marcador(x = pos.x(), y = pos.y() - 1)
      const s = new Selector(tablero = t, nroColor = indice)
      return new Jugador(numero = indice, position = pos, 
                         limitePuntaje = puntajeLimiteSeleccionado, 
                         tablero = t ,marcador = m, avatar = avataresElegidos.get(indice-1), selector = s)   
    }

    method mostrarJugadores() {
    jugadores.forEach({j =>
        game.addVisual(j)  // Muestra el sprite del jugador
        j.tablero().mostrar()
        j.mostrarPuntaje()
        game.addVisual(j.selector()) // Muestra su puntaje abajo
        })
    }

    method selectorActual() = self.jugadorActual().selector()

    method tableros() = jugadores.map({j => j.tablero()}) //Muestra los tableros de cada jugador

    method tableroActual() = self.jugadorActual().tablero()

    //method jugadorActual() = jugadores.get(indiceTurno)

    method jugadorActual() = ronda.jugadorActual()

    //method estaEnJuego(jugador) = participantesRonda.contains(jugador) and not jugador.terminoRonda()

    //method hayJugadoresEnJuego() = jugadores.any({ j => self.estaEnJuego(j) })

    // method pasarTurno() {
    //     if (self.hayJugadoresEnJuego()) {
    //         indiceTurno = (indiceTurno + 1) % jugadores.size()
    //         self.saltearQuienNoJuega()
    //         self.reacomodarSelector()
    //         game.say(self.jugadorActual(), self.jugadorActual().indicarSuTurno()) //INDICA EN PANTALLA CUANDO ES EL TURNO DEL JUGADOR ACTUAL
    //     } else {
    //         self.terminarRonda()
    //     }
    // }


    // method saltearQuienNoJuega() {
    //     if (not self.estaEnJuego(self.jugadorActual())) {
    //         indiceTurno = (indiceTurno + 1) % jugadores.size()
    //         self.saltearQuienNoJuega()
    //     }
    // }

    method reacomodarSelector() {
        jugadores.forEach({j => j.selector().reiniciarN()})
    }

    // method pasarTurnoSinJugada() {
    //     self.validarNoHayJugadaPosible()
    //     self.terminarParticipacion()
    //     self.pasarTurno()
    //     //dados.tirar() //dejarlo o no a criterio
    // }

    // method validarNoHayJugadaPosible() {
    //     if (self.tableroActual().hayJugadaPosible()) {
    //         self.error("Todavia hay una jugada posible")
    //     }
    // }

    // method terminarParticipacion() {
    //     const jugador = self.jugadorActual()
    //     const tablero = self.tableroActual()
    //     tablero.sumarPuntos(jugador)
    //     if (tablero.cadaCeldaEstaCerrada()) {
    //         jugador.restar10()
    //     }
    //     tablero.deshabilitarJugada()
    //     dados.habilitarJugadaDado()
    //     jugador.terminoRonda(true) //CAMBIAR ESE TRUE
    // }

    //method jugadoresActivos() = jugadores.filter({ jugador => not jugador.estaEliminado() }) //borra a los jugadores que sobrepasaron los limites de puntos.

    method jugadoresActivos() = ronda.jugadoresActivos()

    method terminarRonda() {
        const restantes = self.jugadoresActivos()
        if (restantes.size() == 1) {
            self.terminarPartida()
            }else if(restantes.isEmpty()){
                self.empezarOvertime()
            }else {
            self.empezarRonda(restantes)
        }
    }

    method empezarOvertime(){
        participantesRonda = ronda.participantes()
        participantesRonda.forEach({jugador=> jugador.reiniciarPuntaje()})
        self.empezarRonda(participantesRonda)
    }

    // method empezarRonda(participantes) {
    //     participantesRonda = participantes
    //     self.tableros().forEach({ tablero => tablero.reiniciarCelda() })
    //     jugadores.forEach({ jugador => jugador.terminoRonda(false) }) //CAMBIAR ESE FALSE
    //     indiceTurno = 0
    //     self.saltearQuienNoJuega()
    //     self.reacomodarSelector()
    // }

    method empezarRonda(participantes) {
        self.tableros().forEach({ tablero => tablero.reiniciarCelda() })
        ronda = new Ronda(participantes = participantes)
        jugadores.forEach({ jugador => jugador.terminoRonda(false) }) //CAMBIAR ESE FALSE
        self.reacomodarSelector()
    }

    method terminarPartida() {
        ganadorVisual.ganador(self.mostrarGanador()) 
        finPartida.siguienteEstado(self)
    }

    method mostrarGanador() {
      return if (self.jugadoresActivos().isEmpty()) {
        jugadores.min({j => j.puntaje()})
      } else {
        self.jugadoresActivos().first()
      }
    }

    method moverDerecha() {
        //selector.moverDerecha()
        estado.presionarDerecha(self)
    }

    method moverIzquierda() {
        //selector.moverIzquierda()
        estado.presionarIzquierda(self)
    }

    method presionarArriba() {
        estado.presionarArriba(self)
    }

    method presionarAbajo() {
        estado.presionarAbajo(self)
    }

    method presionarEspacio() {
        estado.presionarEspacio(self)
    }

    method presionarG() {
        estado.presionarG(self)
    }

    method presionarDelete() {
        estado.presionarDelete(self)
    }

    method alterarRejasCeldas() {
        estado.levantarRejas(self)
    }

    // method elegirCelda() {
    //     self.tableroActual().elegir(self.selectorActual().numeroSeleccionado(), dados.puntaje())
    // }

    method elegirCelda() {
        ronda.elegirCelda(self.selectorActual())
    }

    // method tirarDados() {
    //     dados.tirar()
    //     self.tableroActual().habilitarJugada()
    //     self.pasarTurnoSinJugada()
    // }

    method tirarDados() {
        ronda.tirarDados()
        if(not ronda.hayJugadoresEnJuego()){
            self.terminarRonda()
        }
    }

    // method confirmarJugada() {
    //     self.tableroActual().confirmarJugada(self.jugadorActual())
    //     if (self.tableroActual().yaNoHayJugadas()) {
    //         self.terminarParticipacion()
    //     }
    //     self.pasarTurno()
    // }

    method confirmarJugada() {
        ronda.confirmarJugada()
        if(not ronda.hayJugadoresEnJuego()){
            self.terminarRonda()
        }
    }

    // method cancelarJugada() {
    //     self.tableroActual().cancelarSeleccion()
    //     self.tableroActual().habilitarJugada()
    // }

    method cancelarJugada() {
        ronda.cancelarJugada()
    }


    method levantarRejas() {
        self.validarSiPuedenLevantarRejas()
        self.tableros().forEach({ tableroT => tableroT.levantarRejas() })
    }

    method validarSiPuedenLevantarRejas() {
        if (!self.estanTodosLosTablerosCerrados()) {
            self.error("todos los tableros no tienen sus celdas cerradas")
        }
    }

    method estanTodosLosTablerosCerrados() {
        return self.tableros().all({ tableroT => tableroT.cadaCeldaEstaCerrada() })
    }
}