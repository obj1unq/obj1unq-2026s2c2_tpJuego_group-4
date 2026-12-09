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

    method enemigosEn(columnas) =
        columnas.map({columna => self.crearEnemigo(columna)}) //foreach

    method crearEnemigo(columna)

    method posicionInicial(columna) =
        game.at(columna, 4.randomUpTo(8).truncate(0))

}



object nivel1 inherits Nivel {
    override method puntosParaGanar() = 125

    override method siguienteNivel() = nivel2

    override method enemigosPorNivel() = self.enemigosEn([1, 7, 5, 0, 3])

    override method crearEnemigo(columna) =
        new Ligero(position = self.posicionInicial(columna))
}

object nivel2 inherits Nivel {
    override method puntosParaGanar() = 300

    override method siguienteNivel() = nivel3

    override method enemigosPorNivel() = self.enemigosEn([1, 5, 3])

    override method crearEnemigo(columna) =
        new Kamikaze(position = self.posicionInicial(columna))
}

object nivel3 inherits Nivel {
    override method puntosParaGanar() = 999

    override method enemigosPorNivel() {
        return [new Jefe(position = game.at(5, 6))]
    }

    override method crearEnemigo(columna) =
        new Jefe(position = self.posicionInicial(columna))
    
    override method siguienteNivel() = finDelJuego

}

object finDelJuego {
    method llegar(){mecanicas.ganar()}
}