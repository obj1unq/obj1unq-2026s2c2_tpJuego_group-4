import wollok.game.*
import naveJugador.*
import proyectil.*
import direcciones.*


class Enemigo {
    var property position
    var property vida = self.vidaInicial()
    var property direccion = 1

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
        const siguienteX = position.x() + direccion

        if (siguienteX < 0 || siguienteX >= game.width()) {
            direccion = direccion * -1
        }

        position = game.at(
            position.x() + direccion,
            position.y()
        )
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

    var lanzado = false
    var trayectoriaDePicada = null 

    override method image() = "enemigoKamikaze.png"

    override method vidaInicial() = 2

    override method puntosQueOtorga() = 100

    override method danioEnMedios() = 2 

    override method intervaloDisparo() = 3000 

    override method intervaloMovimiento() = if (lanzado) 100 else 300

    method tiempoHastaLanzarse() = 3000.randomUpTo(10000).truncate(0)

    override method aparecer() {
        super()
        self.lanzamiento()
    }

    method lanzarse() {
        if (game.hasVisual(self) and not lanzado) {
            lanzado = true
            trayectoriaDePicada = new Trayectoria(origen = position, destino = jugador.position())
            self.reiniciarMovimiento()
        }
    }

    override method mover() {
        if (lanzado) self.avanzarEnPicada() else super()
        self.chocarConLoQueHay()        
    }

    method chocarConLoQueHay() {
        game.colliders(self).forEach({ objeto => self.chocarCon(objeto) })
    }

    method avanzarEnPicada() {
        const siguiente = trayectoriaDePicada.siguiente(position)

        if (tablero.dentro(siguiente)) {
            position = siguiente
        } else {
            self.volverAFormacion()
        }
    }

    method chocarCon(objeto) {
        if (game.hasVisual(self) and objeto.esBlancoDe(self.bando())) {
            objeto.recibirDaño(self.danioEnMedios())
            self.volverAFormacion()
        }
    }

    method volverAFormacion() {
        lanzado = false
        position = game.at(5.randomUpTo(9).truncate(0), 5)
        self.reiniciarMovimiento()          
        self.lanzamiento()   
    }

    method reiniciarMovimiento() {
        game.removeTickEvent("moverEnemigo" + self.identity())
        self.iniciarMovimiento()
    }

    method lanzamiento(){
        game.schedule(self.tiempoHastaLanzarse(), {self.lanzarse()})
    }

}

