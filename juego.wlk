import mainJuego.*
import wollok.game.*
import jugadores.*
import tablero.*
import elementos.*
import estados.*
import fondos.*
import config.*

object elPreso {
    var property estado = inicio // "INICIO", "SELECCION_JUGADORES", "SELECCION_AVATARES", "SELECCION_PUNTAJE", "JUGANDO"
    var ronda = null
    const reproductorMusica = reproductor
    var tipoPartida = partidaRegular

    const property jugadores = []
    var participantesRonda = []

    const avataresLibres = []
    const property avataresElegidos = []
    var indiceAvatar = 0

    var cantidadJugadoresSeleccionada = 2
    var puntajeLimiteSeleccionado = 50
    const puntajesDisponibles = [50, 100, 150]
    var indicePuntaje = 0
    const property marcadorMenu = new Marcador(x = 6, y = 8)
    const property marcadorGanador = new Marcador(x = 9, y = 6)
    
    method posicionesTableros() = [game.at(1,3), game.at(1,6), game.at(1,9), game.at(1,12)]

    method posicionesJugadores() = [game.at(10, 3), game.at(10, 6), game.at(10, 9), game.at(10, 12)]

    method participantesRonda() = ronda.participantes()


    method empezarJuego() {
      configuracion.configEscenario()
      configuracion.configControles()
      game.addVisual(pantallaInicioVisual)
      reproductorMusica.reproducirCancion("inicio2.mp3")
      game.start()
    }

    method presionarEnter() { //AVANZA A LOS SIGUIENTE ESTADOS DEL JUEGO
      estado.presionarEnter(self)
    }

    method avanzarEstado(_estado) {
       estado.limpiarVisuales()
       estado = _estado
       estado.mostrarVisuales()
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

    method validarAvatarLibre(avatar){
        if(self.esAvatarElegido(avatar)){
            self.error("Este avatar ya fue elegido")
        }
    }

    method todosEligieronAvatar()= avataresElegidos.size() == cantidadJugadoresSeleccionada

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
      avataresLibres.clear()
      avataresElegidos.clear()
      indiceAvatar = 0
      cantidadJugadoresSeleccionada = 2
      indicePuntaje = 0
      puntajeLimiteSeleccionado = 50
      dados.estadoDado(dadoDisponible) //habilito de nuevo el dado  
      tipoPartida = partidaRegular    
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
        j.mostrarTablero()
        j.mostrarPuntaje()
        game.addVisual(j.selector()) // Muestra su puntaje abajo
        })
    }

    method selectorActual() = self.jugadorActual().selector()

    method tableros() = jugadores.map({j => j.tablero()}) //Muestra los tableros de cada jugador

    method jugadorActual() = ronda.jugadorActual()

    method jugadoresActivos() = ronda.jugadoresActivos()

    method resolverRonda() {
        const restantes = self.jugadoresActivos()
        if (restantes.size() == 1) {
            self.terminarPartida()
            }else if(restantes.isEmpty()){
                self.empezarOvertime()
            }else {
            self.empezarRonda(restantes)
        }
        
    }
    method terminarRonda() {
         tipoPartida.terminarRonda(self)
}

    method empezarOvertime(){
        self.reproduciCancionActual("overTime.mp3")
        tipoPartida = overtime
        participantesRonda = ronda.participantes()
        participantesRonda.forEach({jugador=> jugador.reiniciarPuntaje()})
        self.empezarRonda(participantesRonda)
        game.addVisual(avisoOvertime)
        game.schedule(3000, {game.removeVisual(avisoOvertime)})
    }

    method empezarRonda(participantes) {
        self.tableros().forEach({ tablero => tablero.reiniciarCelda() })
        ronda = new Ronda(participantes = participantes)
        jugadores.forEach({ jugador => jugador.terminoRonda() })
        jugadores.forEach({j => j.selector().reiniciarNumeroSelector()})
    }

    method terminarPartida() {
        self.reproduciCancionActual("youwin.mp3")
        ganadorVisual.ganador(self.mostrarGanador()) 
        finPartida.siguienteEstado(self)
    }

    method reproduciCancionActual(cancion) {
        reproductorMusica.detenerCancion()
        reproductorMusica.reproducirCancion(cancion)
    } 

    method mostrarGanador() {
      return tipoPartida.ganador(self)
    }

    method presionar1() {
      estado.presionar1(self)
    }

    method presionar2() {
      estado.presionar2(self)
    }

    method moverDerecha() {
        estado.presionarDerecha(self)
    }

    method moverIzquierda() {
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


    method elegirCelda() {
        ronda.elegirCelda(self.selectorActual().numeroSeleccionado())
    }


    method tirarDados() {
        ronda.tirarDados()
        self.evaluarFinRonda()
    }

    method confirmarJugada() {
        ronda.confirmarJugada()
        self.evaluarFinRonda()
    }

    method evaluarFinRonda() {
      if(not ronda.hayJugadoresEnJuego()){
            self.terminarRonda()
        }
    }

    method cancelarJugada() {
        ronda.cancelarJugada()
    }
}