#include "core"
#include "math"
#include "bots"

new float:headDir = 1.047
new const FRIEND_WARRIOR = ITEM_FRIEND|ITEM_WARRIOR
new const ENEMY_WARRIOR = ITEM_ENEMY|ITEM_WARRIOR
new const float:PI = 3.14159265359

float:atan2Correcto(float:y, float:x)
{
    new float:angulo = atan(y / x)  // solo da el angulo base sin cuadrante

    if (x < 0.0)
        angulo = angulo + PI         // cuadrantes 2 y 3
    
    if (angulo < 0.0)
        angulo = angulo + 2.0 * PI  // pasar de [-PI,PI] a [0, 2PI]

    return angulo
}

fight() {
    new float:x, float:y, float:z
    
    new item, sound
    new float:yaw
    new float:pitch
    new id
    new float:xLider, float:yLider
    new float:distancia
    new float:ladoCuadrado=6.0
    new float:posicionEnCuadradoX, float:posicionEnCuadradoY
    new float:dist
    new estadoBot=0
    new float:distanciaCuadradoAnterior=100.0
    new tick=0

    dispersarBOTS()

    for (;;) {

        if (getID() == 0)
        {
            getLocation(x, y, z)
            // Detectar si hay una pared u obstaculo adelante
            if(sight() < 7.0) {
                rotate(getDirection()+3.1415)//180 grados
                wait(2.0)
                walk()
                wait(1.0)
            }else{
                stand()
                wait(1.0)
            }
            crouch()
            wait(1.0)
            say(1)
            continue
        }
        
        if(estadoBot == 0){
            stand()
            distancia=hear(item,sound,yaw,pitch,id)
            if (item == FRIEND_WARRIOR){
                new float:xbot,float:ybot,float:zbot
                getLocation(xbot, ybot, zbot)
                xLider = xbot+distancia*cos(getDirection()+yaw)
                yLider = ybot+distancia*sin(getDirection()+yaw)
                estadoBot=1
            }
        }

        if(estadoBot == 1){
            getLocation(x, y, z)
            calcularPuntoPerimetroCuadrado(
                xLider, yLider,
                x, y,
                ladoCuadrado,
                posicionEnCuadradoX, posicionEnCuadradoY
            )
            estadoBot=2
        }

        if (estadoBot == 2){
            
            getLocation(x, y, z)
            new float:dx = posicionEnCuadradoX - x
            new float:dy = posicionEnCuadradoY - y
            new float:distanciaActual = sqrt(dx * dx + dy * dy)
            printf("Posicion dentro del cuadrado: %f %f^n", posicionEnCuadradoX, posicionEnCuadradoY)
            printf("Posicion actual: %f %f^n", x, y)
            printf("distancia de la posicion al cuadrado: %f^n", distanciaActual)

            rotarHaciaPuntoDestino(posicionEnCuadradoX, posicionEnCuadradoY, x, y)

            estadoBot=3

        }

        if(estadoBot == 3){
            getLocation(x, y, z)
            new float:dx = posicionEnCuadradoX - x
            new float:dy = posicionEnCuadradoY - y
            new float:distanciaActual = sqrt(dx * dx + dy * dy)
            printf("x , y = %f , %f^n", x, y)
            printf("xlider,ylider = %f , %f^n", xLider, yLider)
            printf("[%d] distancia de la posicion al cuadrado: %f^n", getID(), distanciaActual)
            if (distanciaActual < 0.15){
                estadoBot=4
                new float:distanciaLider
                new float:dxLider = xLider - x
                new float:dyLider = yLider - y
                distanciaLider=sqrt(dxLider*dxLider+dyLider*dyLider)
                printf("[%d] bot  llego al destino", getID())
                printf("[%d] distancia de la posicion al cuadrado: %f^n", getID(), distanciaActual)
                printf("[%d] distancia de la posicion al lider: %f^n", getID(), distanciaLider)
                stand()
                break
            }

            if(buscarBotAliados(dist, yaw, id)){
                if(dist < 2.0){
                    printf("bot encontrado a distancia < 1 %f", dist)
                    walk()
                    wait(0.02)
                    rotate(getDirection()+PI/3.0)
                    walk()
                    wait(0.02)
                    continue
                }
            }
            printf("[%d] dist actual , dista anterior 1 = %f , %f^n", getID(), distanciaActual, distanciaCuadradoAnterior)
            new float:variacionDistancia = distanciaActual - distanciaCuadradoAnterior
            printf("[%d] variacionDistancia = %f^n", getID(), variacionDistancia)
            if(variacionDistancia > 0.0){
                estadoBot=0
                tick=0
                printf("[%d] dist actual , dista anterior 2 = %f , %f^n", getID(), distanciaActual, distanciaCuadradoAnterior)
                printf("[%d] poniendo estado 0 ^n", getID())
                distanciaCuadradoAnterior=100.0
                continue
            }
            tick++
            if(isStanding() && tick%2 == 0){
                stand()
                wait(1.0)
                printf("[%d] bot estaba parado ",getID())
                rotate(getDirection()+1.5708)
                wait(1.0)
                walk()
                wait(1.0)
                tick=0
                continue
            }
            if(variacionDistancia == 0.0){
                printf("[%d] variacionDistancia == 0", getID())
                rotate(getDirection()+0.7854)
                walk()
                wait(1.0)
                distanciaCuadradoAnterior = 100.0
                continue
            }
            distanciaCuadradoAnterior = distanciaActual
            walk()
            wait(0.1)
        }
    }
}

rotarHaciaPuntoDestino(float:xDestino, float:yDestino, float:xActual, float:yActual){

    new float:dx = xDestino - xActual
    new float:dy = yDestino - yActual
    new float:angulo = atan2Correcto(dy, dx)
    rotate(angulo)

    while (isRotating())
    {
        wait(0.05)
    }

}

calcularPuntoPerimetroCuadrado(
    float:xLider, float:yLider,
    float:xBot, float:yBot,
    float:L, // longitud del lado del cuadrado
    &float:outX, &float:outY
)
{
    new id = getID()

    new float:h = L / 2.0

    new float:minX = xLider - h
    new float:maxX = xLider + h
    new float:minY = yLider - h
    new float:maxY = yLider + h

    // cantidad de bots (puedes ajustar esto si tienes el total real)
    new maxBots = getMates() - 1

    // índice normalizado [0,1)
    new float:t = float(id - 1) / float(maxBots)

    // perímetro total (normalizado en 4 lados)
    new float:lado = t * 4.0

    // recorrer el perímetro
    if (lado < 1.0)
    {
        // abajo: izquierda → derecha
        outX = minX + (maxX - minX) * lado
        outY = minY
    }
    else if (lado < 2.0)
    {
        // derecha: abajo → arriba
        lado -= 1.0
        outX = maxX
        outY = minY + (maxY - minY) * lado
    }
    else if (lado < 3.0)
    {
        // arriba: derecha → izquierda
        lado -= 2.0
        outX = maxX - (maxX - minX) * lado
        outY = maxY
    }
    else
    {
        // izquierda: arriba → abajo
        lado -= 3.0
        outX = minX
        outY = maxY - (maxY - minY) * lado
    }
}

dispersarBOTS(){
    walk()
    for (new i = 0; i < 18; i++) {
        new float:dist
        new float:yaw
        new id
        if (buscarBotAliados(dist, yaw, id)){
            stand()
            // Si está a la izquierda, gira derecha
            if (yaw < 0.0)
            {
                rotate(getDirection() + 0.75)
            }
            else
            {
                // Si está a la derecha, gira izquierda
                rotate(getDirection() - 0.75)
            }
            while (isRotating())
            {
                wait(0.05)
            }
            walk()
            continue
        }
        wait(0.1)
    }
    stand()
}

buscarBotAliados(&float:dist, &float:yaw, &id)
{
    new item = FRIEND_WARRIOR
    new float:pitch

    dist = 0.0
    yaw = 0.0
    id = -1

    //printf("Buscando amigos")

    watch(item, dist, yaw, pitch, id)

    if (item == FRIEND_WARRIOR)
    {
        //printf("Encontrado item=%d dist=%f yaw=%f pitch=%f id=%d",
            //item, dist, yaw, pitch, id)
        return true
    }

    return false
}

caminarEsquivandoCosas(){

    new float:dist
    new float:yaw
    new id
    printf("sight: %f^n", sight())
    if (sight() < 5.0){
        printf("esquivando sight")
        stand()
        // Si está a la izquierda, gira derecha
        if (yaw < 0.0)
        {
            rotate(getDirection() + PI/2)
        }
        else
        {
            // Si está a la derecha, gira izquierda
            rotate(getDirection() - PI/2)
        }
        while (isRotating())
        {
            wait(0.05)
        }
        walk()
        wait(5)
    }else{
        walk()
    }
}
    

rotarCabeza(){
    printf("rotando cabeza")
    if(getHeadYaw() == headDir)
        headDir = -headDir
    rotateHead(headDir)
    
    while (isHeadRotating())
    {
        wait(0.05)
    }
}

// Entrada principal
main() {
    switch (getPlay()) {
        case PLAY_FIGHT:  fight()
        case PLAY_SOCCER: fight()
        case PLAY_RACE:   fight()
    }
}
