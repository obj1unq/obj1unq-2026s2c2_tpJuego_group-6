import wollok.game.*
import elementos.*
import jugadores.*
import estados.*
import juego.*
class Tablero {
    var estadoEleccion = tableroEligiendo //tableroEligiendo o tableroUsado, indica si se puede elegir algunas de las celdas o ninguna
    const posicionInicial
    const celdasElegidas = []
    // const juego = elPreso

    method estadoEleccion(_estadoEleccion) {
      estadoEleccion = _estadoEleccion
    }

    const celdas = (1..9).map { numero =>
        new Celda(
            position = posicionInicial.right(numero - 1),
            numero = numero
        )
    }

    method posicionSelector(numeroS) {
      return celdas.get(numeroS - 1).position()
    }

    method hayUnaCeldaPosible() {
      //entre las celdas abiertas, chequea si hay al menos una que cumpla con el puntaje de los dados actual
      return celdas.any({celda => not celda.esCeldaCerrada() and celda.numero() == dados.puntaje()})
    }
    method yaNoHayJugadas() = self.cadaCeldaEstaCerrada() || self.celdasRestantes() == 1 

    method hayDosCeldasPosible() {
      //busca las dos celdas posibles que de la suma de esas dos celdas, de el puntaje de los dados actual
      return self.celdasAbiertas().any({celda1 => self.celdasAbiertas().any({celda2 => celda1 != celda2 and 
                                        celda1.numero() + celda2.numero() == dados.puntaje()})})
    }

    method celdasAbiertas() = celdas.filter({celda => not celda.esCeldaCerrada()})

    method deshabilitarJugada() {
      estadoEleccion = tableroUsado
    }

    method hayJugadaPosible() {
      return self.hayUnaCeldaPosible() or self.hayDosCeldasPosible() or not self.esCelda1()
    }

    method esCelda1() {
      return celdas.any({celda => celda.numero() == 1})
    }

    method habilitarJugada() {
        estadoEleccion = tableroEligiendo
    }

    method elegir(numeroCelda, puntaje){
        const celda = celdas.get(numeroCelda - 1) 
        self.validarPuedeElegir(celda)
        celda.alternarEstado()
        celdasElegidas.add(celda)
        self.evaluarElegidas(puntaje)
    }

    // method mostrarVisualSelector(selector) {
    //     game.removeVisual(selector)         
    //     game.addVisual(selector)            
    // }

    method validarPuedeElegir(celda) {
        if(not estadoEleccion.puedeElegir() or celda.esCeldaCerrada() or celdasElegidas.size() >= 2){
            self.error("no puede elegir la celda")
        }
    }

    method evaluarElegidas(puntaje){
        self.validarEvaluarElegidas(self.sumaElegidas(),puntaje)
        celdasElegidas.forEach({celda => celda.alternarEstado()})
        celdasElegidas.clear()
        estadoEleccion.avanzarEstado(self)              
    }


    method validarEvaluarElegidas(suma,puntaje) {
        if(suma <= puntaje or (celdasElegidas.size() == 2 and suma != puntaje)){
            self.error("no se puede elegir")
        }
    }

    method validarPuedeConfirmar() {
       if (self.sumaElegidas() != dados.puntaje()) {
           self.error("La suma de las celdas elegidas no coincide con el puntaje obtenido")
       }
    }

    method confirmarJugada(jugador) {
        self.validarPuedeConfirmar()
        celdasElegidas.clear()
        estadoEleccion.avanzarEstado(self)
        dados.habilitarJugadaDado()
    }

    method sumarPuntos(jugador){
        jugador.sumarPuntos(self.celdasRestantes()) 
    }  

    method sumaElegidas(){
        return celdasElegidas.sum({celda => celda.numero()})
    }

    method celdasRestantes(){
        return celdas.filter({celda=> not celda.esCeldaCerrada()}).sum({celda=>celda.numero()})
    }

    method mostrar() {
        celdas.forEach({celda => celda.mostrar()})
    }

    method alternarCelda(numero) {
        celdas.get(numero - 1).alternarEstado()
    }

    method cadaCeldaEstaCerrada() {
        return celdas.all({celda => celda.esCeldaCerrada()}) 
    }

    method cancelarSeleccion() {
        celdasElegidas.forEach({ celda => celda.alternarEstado() })
        celdasElegidas.clear()
    }

    method reiniciarCelda(){
        celdas.filter({celda=> celda.esCeldaCerrada()}).forEach({celda=> celda.alternarEstado()})
    }
}