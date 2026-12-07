import wollok.game.*


object tablero {
    method validarDentro(position) {
        if (not self.dentro(position)) {
            self.error(position.toString() + " no está dentro del tablero ")
        }
    }

    method dentro(position) {
        return position.x().between(0, game.width() -1) and position.y().between(0, game.height() -2)
    }
}

class Direccion {

    method puedeMoverDesde(position, limiteY, _limiteX) 

    method siguiente(position) {
        const nueva = self.nuevaPos(position) 
        tablero.validarDentro(nueva)
        return nueva
    }

    method nuevaPos(position) 

    method opuesta()

}

object arriba inherits Direccion {
    
    override method nuevaPos(position) = position.up(1) 

    override method puedeMoverDesde(position, limiteY, _limiteX) = position.y() < limiteY

    override method opuesta() = abajo

}


object abajo inherits Direccion {
    
    override method puedeMoverDesde(position, _limiteY, _limiteX) = position.y() > 0

    override method nuevaPos(position) = position.down(1)

    override method opuesta() = arriba

}

object derecha inherits Direccion{
 
    override method puedeMoverDesde(position, _limiteY, limiteX) = position.x() < limiteX

    override method nuevaPos(position) = position.right(1)

    override method opuesta() = izquierda
    
}

object izquierda inherits Direccion{

    override method puedeMoverDesde(position, _limiteY, _limiteX) = position.x() > 0
  
    override method nuevaPos(position) = position.left(1)

    override method opuesta() = derecha

}

class Trayectoria {

    const origen
    const destino

    method longitud() =
        (destino.x() - origen.x()).abs().max((destino.y() - origen.y()).abs())

    method siguiente(position) {
        const pasoActual = (position.x() - origen.x()).abs().max((position.y() - origen.y()).abs()) + 1
        const avance = pasoActual / self.longitud()

        return game.at(
            origen.x() + ((destino.x() - origen.x()) * avance).round(),
            origen.y() + ((destino.y() - origen.y()) * avance).round()
        )
    }

    method nuevaPos(position) = self.siguiente(position) 

}