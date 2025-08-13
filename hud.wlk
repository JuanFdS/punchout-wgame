class Visual {
    const property image
    const property position

    method addTo(wollokGame) {
        wollokGame.addVisual(self)
    }
    method removeFrom(wollokGame) {
        wollokGame.removeVisual(self)
    }
}

class Stats {
    var property boxerName
    const boxer
    const property position

    method text() = boxerName + "\n" + "Health: " + boxer.health() + "%\n"
    method textColor() = "FFFFFF"
}

object hud {
    method addToGame(wollokGame, player, opponent) {
        const topLeftPosition = new Position(x= 5, y= wollokGame.height() * 0.2)
        const hintWidth = 7
        const hintHeight = 7

        const arrowHints = [
            new Visual(image="Q_Key_Dark.png", position=topLeftPosition),
            new Visual(image="E_Key_Dark.png", position=topLeftPosition.right(hintWidth * 2)),
            new Visual(image="A_Key_Dark.png", position=topLeftPosition.down(hintHeight * 2)),
            new Visual(image="D_Key_Dark.png", position=topLeftPosition.right(hintWidth * 2).down(hintHeight * 2))
        ]
        arrowHints.forEach({ arrowHint => arrowHint.addTo(wollokGame) })

        const stats = [
            new Stats(boxerName="Muhammad AI", boxer = opponent, position = opponent.position().right(30).up(10)),
            new Stats(boxerName="You", boxer = player, position = player.position().right(30))
        ]

        stats.forEach({ stat => game.addVisual(stat) })
    }
}
