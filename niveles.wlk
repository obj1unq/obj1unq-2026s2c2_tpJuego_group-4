import wollok.game.*
import mecanicas.*
import navesEnemigas.*
import naveJugador.*
import pantallas.*



class Nivel {
    method puntosParaGanar() 

    method siguienteNivel()

    method danioDeNave() = self.enemigosPorNivel().get(0).danioEnMedios() / 2 

    method llegar(){mecanicas.cambiarNivel(self)}

    method cargar() {
        pantallaCarga.aparecer(self)
    }

    method configurarNivel() {
        jugador.iniciarNivel(self)
        mecanicas.iniciarPartida(self.enemigosPorNivel())
    }

    method enemigosPorNivel()
}



object nivel1 inherits Nivel {
    override method puntosParaGanar() = 125

    override method siguienteNivel() = nivel2

    override method enemigosPorNivel() {
        return [new Ligero(position = game.at(1, 4.randomUpTo(8).truncate(0))),
                new Ligero(position = game.at(7, 4.randomUpTo(8).truncate(0))),
                new Ligero(position = game.at(5, 4.randomUpTo(8).truncate(0))),
                new Ligero(position = game.at(0, 4.randomUpTo(8).truncate(0))),
                new Ligero(position = game.at(3, 4.randomUpTo(8).truncate(0)))]
    }
}

object nivel2 inherits Nivel {
    override method puntosParaGanar() = 300

    override method siguienteNivel() = nivel3

    override method enemigosPorNivel() {
        return [new Kamikaze(position = game.at(1, 4.randomUpTo(8).truncate(0))),
                new Kamikaze(position = game.at(5, 4.randomUpTo(8).truncate(0))),
                new Kamikaze(position = game.at(3, 4.randomUpTo(8).truncate(0)))]
    }
}

object nivel3 inherits Nivel {
    override method puntosParaGanar() = 999

    override method enemigosPorNivel() {
        return [new Jefe(position = game.at(5, 6))]
    }
    
    override method siguienteNivel() = finDelJuego

}

object finDelJuego {
    method llegar(){mecanicas.ganar()}
}