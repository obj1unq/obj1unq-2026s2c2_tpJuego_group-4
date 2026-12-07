import wollok.game.*
import naveJugador.*
import proyectil.*
import direcciones.*


class Enemigo {
    var property position
    var property vida = self.vidaInicial()
    var property direccion = derecha

    method image()

    method vidaInicial() 

    method puntosQueOtorga()

    method danioEnMedios()

    method intervaloDisparo() 

    method intervaloMovimiento() = 300

    method trayectoriaDeDisparo() = abajo

    method posicionDeDisparo() = position.down(1)

    method bando() = bandoEnemigo

    method esBlancoDe(bando) = bando.puedeHerirAEnemigos()
    
    method recibirDaño() {
        vida = vida - 1

        if (vida <= 0) {
            self.morir()
        }
    }

    method aparecer() {
        game.addVisual(self)
        self.iniciarMovimiento()
        self.iniciarDisparos()
    }

    method morir() {
        jugador.sumarPuntos(self.puntosQueOtorga())
        self.desaparecer()
    }

    method desaparecer() {
        game.removeTickEvent("moverEnemigo" + self.identity())
        game.removeTickEvent("dispararEnemigo" + self.identity())

        if (game.hasVisual(self)) {
            game.removeVisual(self)
        }
        
    }

    method iniciarMovimiento() {
        game.onTick( self.intervaloMovimiento(), "moverEnemigo" + self.identity(), { self.mover() })    
    }

    method mover() {
        self.moverEnFormacion()
    }

    method moverEnFormacion() {
        if (not tablero.dentro(direccion.nuevaPos(position))) {
            direccion = direccion.opuesta()   
        }

        position = direccion.nuevaPos(position)
    }


    method iniciarDisparos(){
        game.onTick(self.intervaloDisparo(), "dispararEnemigo" + self.identity(), { self.disparar() }) 
    }

    method disparar() {
        const proyectil = new ProyectilEnemigo(
            position = self.posicionDeDisparo(),
            trayectoria = self.trayectoriaDeDisparo(),
            danioEnMedios = self.danioEnMedios()
        )

        proyectil.lanzar()
    }

}



class Ligero inherits Enemigo {

    override method image() = "enemigoLigero.png"

    override method vidaInicial() = 1

    override method puntosQueOtorga() = 25

    override method danioEnMedios() = 1

    override method intervaloDisparo() = 3000
}


class Jefe inherits Enemigo {
    override method image() = "enemigoJefe.png"

    override method vidaInicial() = 3

    override method puntosQueOtorga() = 999   

    override method danioEnMedios() = jugador.vidaEnMedios()

    override method intervaloDisparo() = 3000

    override method trayectoriaDeDisparo() =
        new Trayectoria(
            origen = self.posicionDeDisparo(), destino = jugador.position()
            )
}


class Kamikaze inherits Enemigo {

    var estadoLanzamiento = enFormacion

    override method image() = "enemigoKamikaze.png"

    override method vidaInicial() = 2

    override method puntosQueOtorga() = 100

    override method danioEnMedios() = 2 

    override method intervaloDisparo() = 3000 

    override method intervaloMovimiento() = estadoLanzamiento.intervaloMovimiento()

    method tiempoHastaLanzarse() = 3000.randomUpTo(10000).truncate(0)


    override method aparecer() {
        super()
        self.lanzamiento()
    }

    method lanzamiento(){
        game.schedule(self.tiempoHastaLanzarse(), {self.lanzarse()})
    }

    method lanzarse() {
        if (game.hasVisual(self)) {
            estadoLanzamiento.lanzar(self)
        }
    }

    method volverAFormacion() {
        self.cambiarEstado(enFormacion)
        position = game.at(5.randomUpTo(9).truncate(0), 5)
        self.reiniciarMovimiento()          
        self.lanzamiento()   
    }

    method reiniciarMovimiento() {
        game.removeTickEvent("moverEnemigo" + self.identity())
        self.iniciarMovimiento()
    }

    method entrarEnPicada() {
        self.cambiarEstado(
            new Lanzado(trayectoria = new Trayectoria(origen = position, destino = jugador.position()))
        )
    }

     method cambiarEstado(nuevoEstado) {
        estadoLanzamiento = nuevoEstado
        self.reiniciarMovimiento()   
    }


    override method mover() {
        estadoLanzamiento.mover(self)
        self.chocarConLoQueHay()        
    }

    method avanzarEnPicada(trayectoria) {
        const siguiente = trayectoria.siguiente(position)

        if (tablero.dentro(siguiente)) {
            position = siguiente
        } else {
            self.volverAFormacion()
        }
    }

    method chocarConLoQueHay() {
        game.colliders(self).forEach({ objeto => self.chocarCon(objeto) })
    }

    method chocarCon(objeto) {
        if (game.hasVisual(self) and objeto.esBlancoDe(self.bando())) {
            objeto.recibirDaño(self.danioEnMedios())
            self.volverAFormacion()
        }
    }

}


class Lanzado {

    const trayectoria 

    method intervaloMovimiento() = 300

    method lanzar(_kamikaze) {}

    method mover(kamikaze) {
        kamikaze.avanzarEnPicada(trayectoria)
    }


}

object enFormacion {

    method intervaloMovimiento() = 300

    method mover(kamikaze) {
        kamikaze.moverEnFormacion()
    }

    method lanzar(kamikaze) {
        kamikaze.entrarEnPicada()
    }
}


