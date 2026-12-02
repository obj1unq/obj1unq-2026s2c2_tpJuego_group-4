import wollok.game.*
import direcciones.*
import contador.*
import mecanicas.*
import proyectil.*
import niveles.*



/*
vida completa         |               vida por la mitad            (se calculará como un rango de 1..5 para una vida completa y de 6..10 para una vida incompleta)
            1                    ==>                         6
            2                    ==>                         7
            3                    ==>                         8
            4                    ==>                         9
            5                    ==>                         10
*/

object jugador {
    var property position = game.at(7, 2)
    var vidasEnMedios = 10
    var property puntosHastaAhora = 0
    var property nivelEnElQueEsta = nivel1
    var estadoDeDisparo = disparoListo


    method image() = "naveJugador.png"

    method vidas() = vidasEnMedios / 2

    method vidaEnMedios() = vidasEnMedios

    method esBlancoDe(bando) = bando.puedeHerirAlJugador()

    method mover(direccion) {
        if (direccion.puedeMoverDesde(position, 3, game.width() - 1)) {
            position = direccion.siguiente(position)
        }
    }

    method moverseA(_direcion){
		self.mover(_direcion)
    }

    method disparar() {
        estadoDeDisparo.disparar(self)
    }

    method sumarPuntos(cantidad) {
        score.agregarPuntos(cantidad)
        puntosHastaAhora += cantidad
        if (puntosHastaAhora >= nivelEnElQueEsta.puntosParaGanar()) {
            mecanicas.completarNivel()
        }
    }

    method recibirDaño(danioEnMedios) {
        vidasEnMedios = (vidasEnMedios - danioEnMedios).max(0)
        contadorDeVidas.actualizar(vidasEnMedios)
        self.hacerMorirSiCorresponde()
    }

    method validarMuerte(){
        if (vidasEnMedios != 0) {
            self.error("Todavía no se puede morir...")
        }
    }

    method hacerMorirSiCorresponde() {
        self.validarMuerte()
        self.morir()
    }

    method lanzarProyectil() {
        new ProyectilJugador(position = position.up(1), trayectoria = arriba).lanzar()
    }

    method morir() {mecanicas.perder()}

    method reiniciar() {
        position = game.at(7, 2)
        vidasEnMedios = 10
        puntosHastaAhora = 0
        nivelEnElQueEsta = nivel1
        score.reiniciar()
        estadoDeDisparo = disparoListo
    }

    method iniciarNivel(nivel) {
        nivelEnElQueEsta = nivel
        puntosHastaAhora = 0
        score.reiniciar()
        estadoDeDisparo = disparoListo
    }

    method tiempoDeRecarga() = 300

    method estadoDeDisparo(estado) {estadoDeDisparo = estado}

}

object disparoListo {
    method disparar(nave){
        nave.lanzarProyectil()
        nave.estadoDeDisparo(disparoRecargando)
        game.schedule(nave.tiempoDeRecarga(), {nave.estadoDeDisparo(self)})
    }
}

object disparoRecargando {
    method disparar(nave) {}
}




