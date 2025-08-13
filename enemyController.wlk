import wollok.game.*
import player.*
import animation.*
import attackPositions.*

object enemyController {
    const dodges = [
        { boxer => boxer.dodgeLeft() },
        { boxer => boxer.dodgeRight() }
    ]

    const punches = [
        self.punch(["enemy_attack_left_1.png", "enemy_attack_left_2.png", "enemy_attack_left_3.png"], 1.5, left, [0]),
        self.punch(["enemy_attack_right_1.png", "enemy_attack_right_2.png", "enemy_attack_right_3.png"], 1.5, right, [0]),
        self.punch(["enemy_attack_right_1.png", "enemy_attack_left_1.png", "enemy_attack_left_3.png"], 1.5, left, [0,1])
        ]

    const actions = dodges + punches

    method punch(frames, framesPerSecond, position, invincibilityFrames) {
        return {boxer =>
                boxer.tryToChangeStateTo(
                    new TelegraphingPunch(
                            animation=new Animation(
                                images=frames,
                                loop=false,
                                framesPerSecond=framesPerSecond),
                            attackPosition=position,
                            invincibilityFrames=invincibilityFrames
                    )
                )
                }
    }

    method start(boxer) {
        game.onTick(1500, "enemyMove", {
            actions.anyOne().apply(boxer)
        })
        boxer.onExitedDamaged({
            punches.anyOne().apply(boxer)
        })
    }
}
