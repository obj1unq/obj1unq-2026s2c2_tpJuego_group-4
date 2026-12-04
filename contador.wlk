import wollok.game.*
import naveJugador.*


class ContadorDePuntaje {     // sirve para el score solamente, la vida se maneja mediante imágenes
    const property position 
    var valor = 0

    method valorDelContador() = valor

    method agregarAlJuego() {
        game.addVisual(new Unidad(contador = self))
        game.addVisual(new Decena(contador = self))
        game.addVisual(new Centena(contador = self))
    }

    method agregarPuntos(cantidad) {
        valor += cantidad
    }

    method reiniciar() {
        valor = 0
    }

}

class Digito {
    const contador 

    method image() = self.valor(contador.valorDelContador()).toString()+".png"

    method valor(valorDelCont)

    method position() = contador.position().right(self.offset()+1)

    method offset() 

    method esBlancoDe(_bando) = false
}

class Unidad inherits Digito{
    override method offset() = 2

    override method valor(valorQueRecibePorUnidad) = valorQueRecibePorUnidad % 10 // resto de la unidad
}

class Decena inherits Digito {
    override method offset() = 1
    
    override method valor(valorQueRecibePorDecena) = (valorQueRecibePorDecena.div(10)) % 10
}

class Centena inherits Digito {
    override method offset() = 0

    override method valor(valorQueRecibePorCentena) = valorQueRecibePorCentena.div(100) % 10
}

class ContadorDeVidas {
    const corazones = [1, 2, 3, 4, 5].map({x => new Vida(position = game.at(x, 9))})    // traté de eliminar lo que parece ser código duplicado con un map, al igual que en la instanciación de las naves enemigas .3.

    method agregarAJuego() {
        corazones.forEach{corazon => game.addVisual(corazon)}
        self.actualizar()
    }

    method actualizar() {
        corazones.forEach{corazon => corazon.actualizarEstadoSegunVida(jugador.vidaEnMedios())}
    }

    method imagenDelCorazon(indice) = corazones.get(indice).image()
}

class Vida {
    var property position
    var property estado = corazonCompleto

    method image() = estado.image()

    method esBlancoDe(_bando) = false

    method vidaEnEsteCorazon(vidaEnMedios) = vidaEnMedios - ((self.position().x() - 1) * 2)

    method actualizarEstadoSegunVida(vidaEnMedios) {
        const vidaDeEsteCorazon = self.vidaEnEsteCorazon(vidaEnMedios)
        if (vidaDeEsteCorazon >= 2) {
            self.estado(corazonCompleto)
        } else if (vidaDeEsteCorazon == 1) {
            self.estado(medioCorazon)
        } else {
            self.estado(corazonVacio)
        }
    }
}

// ESTADOS DEL CORAZON
object corazonCompleto {
    method image() = "coraCompleto.png"
}

object medioCorazon {
    method image() = "medioCora.png"
}

object corazonVacio {
    method image() = "sinCora.png"
}

object score {
    const contador = new ContadorDePuntaje(position = game.at(6, 9))

    method valorActual() = contador.valorDelContador()

    method agregarAlJuego() {
        contador.agregarAlJuego()
    }

    method agregarPuntos(cantidad) {
        contador.agregarPuntos(cantidad)
    }

    method reiniciar() {
        contador.reiniciar()
    }
}

object contadorDeVidas {
    const contador = new ContadorDeVidas()

    method agregarAJuego() {
        contador.agregarAJuego()
    }

    method actualizar() {
        contador.actualizar()
    }

    method imagenDelCorazon(indice) = contador.imagenDelCorazon(indice)
}
