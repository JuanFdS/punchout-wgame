import enemyController.*
import player.*
import wollok.game.*
import hud.*

object background {
    method image() = "background.png"
    method position() = game.at(0, 0)
}

object peleitas {
    method setup() {
        game.height(90)
        game.width(100)
        game.cellSize(5)

        const player = new Boxer(
            maxHealth = 100,
            originalPosition = game.at(50, 10),
            idleImage="player_idle.gif",
            punchLeftImage = "player_punch_left.png",
            punchRightImage = "player_punch_right.png",
            dodgeLeftImage = "player_dodge_left.gif",
            dodgeRightImage = "player_dodge_right.gif",
            damagedImage = "player_damaged_1.png",
            defeatedImage="player_defeated.gif",
            celebratingImage="player_celebrating.gif"
        )
        const enemy = new Boxer(
            maxHealth = 100,
            originalPosition = game.at(50, 20),
            idleImage="enemy_idle.gif",
            dodgeLeftImage= "enemy_dodge_left.png",
            dodgeRightImage= "enemy_dodge_right.png",
            damagedImage = "enemy_damaged_2.png",
            punchLeftImage="enemy_attack_left.gif",
            punchRightImage="enemy_attack_right.gif",
            defeatedImage="enemy_defeated.gif",
            celebratingImage="enemy_celebrating.gif"
        )

        player.onPunch { attackPosition => enemy.wasAttackedFrom(attackPosition) }
        enemy.onPunch { attackPosition => player.wasAttackedFrom(attackPosition) }

        enemyController.start(enemy)

        player.onDefeated({ enemy.won() })
        enemy.onDefeated({ player.won() })

        game.addVisual(background)
        game.addVisual(enemy)
        game.addVisual(player)
        hud.addToGame(game, player, enemy)

        keyboard.a().onPressDo({ player.dodgeLeft() })
        keyboard.d().onPressDo({ player.dodgeRight() })
        keyboard.q().onPressDo({ player.punchLeft() })
        keyboard.e().onPressDo({ player.punchRight() })
    }
}
