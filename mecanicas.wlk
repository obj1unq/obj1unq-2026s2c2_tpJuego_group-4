// acá van todas las mecánicas extra, como reiniciar el juego, perder, etc
import wollok.game.*
import pantallas.*
import naveJugador.*
import direcciones.*
import contador.*
import niveles.*


object mecanicas {
    var estado = estadoInicio       
    var enemigos = []
    var controlesConfigurados = false

    method limpiarPantalla() {
        game.clear()
        controlesConfigurados = false
        self.configurarControles()
    }

    method mostrarInicio() {
        estado = estadoInicio
        self.limpiarPantalla()
        game.addVisual(inicio)
    }

    method mostrarInformacion() {
        estado = estadoInformacion
        self.limpiarPantalla()
        game.addVisual(informacion)
    }

    method mostrarReadyInicial() {
        estado = estadoReadyInicial
        self.limpiarPantalla()
        nivel1.cargar()
    }

    method iniciarPartida(enemigosIniciales) {
        enemigos = enemigosIniciales
        estado = estadoEnJuego

        fondo.aparecerSiHaceFalta()
        self.configurarControles()
        game.addVisual(jugador)
        self.configurarContadores()     // de vida y del puntaje
        enemigos.forEach{enemigo => enemigo.aparecer()}

    }

    method configurarContadores() {
        score.agregarAlJuego()
        contadorDeVidas.agregarAJuego()
    }

    method configurarControles() {
        self.configurarControlesSiHaceFalta()
    }

    method configurarControlesSiHaceFalta() {
        if (not controlesConfigurados) {
            self.configurarLosControles()
        }
    }

    method configurarLosControles() {
        keyboard.w().onPressDo({estado.mover(arriba)})
            keyboard.s().onPressDo({estado.mover(abajo)})
            keyboard.a().onPressDo({estado.mover(izquierda)})
            keyboard.d().onPressDo({estado.mover(derecha)})
            keyboard.c().onPressDo({estado.avanzar()})
            keyboard.space().onPressDo({estado.disparar()})
            self.configurarReinicio()
            controlesConfigurados = true
    }

    method configurarReinicio() {
        keyboard.r().onPressDo({ estado.reiniciar() })
    }
    
    method perder() {
        estado.perder()
    }

    method ganar() {
        estado.ganar()
    }

    method completarNivel() {
        jugador.nivelEnElQueEsta().siguienteNivel().llegar()
    }

    method cambiarNivel(nivel) {
        enemigos.forEach{ enemigo => enemigo.desaparecer() }
        estado = estadoReadyInicial
        self.limpiarPantalla()
        nivel.cargar()
    }

    method finalizarEn(pantalla, nuevoEstado) {
        estado = nuevoEstado
        self.limpiarPantalla()
        game.addVisual(pantalla)
    }

    method reiniciarJuego() {
        enemigos.forEach{ enemigo => enemigo.desaparecer() }
        self.limpiarPantalla()
        jugador.reiniciar()
        estado = estadoReadyInicial
        nivel1.cargar()
    }

    method estadoActual() = estado
}

object estadoEnJuego {
    method avanzar() {}

    method mover(direccion) {
        jugador.moverseA(direccion)
    }

    method disparar() {
        jugador.disparar()
    }

    method reiniciar() {}

    method perder() {
        mecanicas.finalizarEn(gameOverWindow, estadoPerdido)
    }

    method ganar() {
        mecanicas.finalizarEn(winWindow, estadoGanado)
    }
}

class EstadoFinal {
    method avanzar() {
        mecanicas.mostrarInformacion()
    }

    method mover(_direccion) {}

    method disparar() {}

    method perder() {}

    method ganar() {}

    method reiniciar() {}
}

object estadoInicio inherits EstadoFinal {}

object estadoInformacion inherits EstadoFinal {
    override method avanzar() {
        mecanicas.mostrarReadyInicial()
    }
}

object estadoReadyInicial inherits EstadoFinal {}

object estadoPerdido inherits EstadoFinal {
    override method reiniciar() {
        mecanicas.reiniciarJuego()
    }
}

object estadoGanado inherits EstadoFinal {}



