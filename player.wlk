import wollok.game.*
import attackPositions.*
import animation.*

class Boxer {
  var property state = new Idle()
  const property originalPosition = new Position(x=50, y=15)
  var _onPunch = { direction => }
  var _onExitedDamaged = {}
  var _onDefeated = {}
  const property maxHealth = 100
  var property health = maxHealth
  
  const property idleImage
  const property punchLeftImage
  const property punchRightImage
  const property dodgeLeftImage
  const property dodgeRightImage
  const property damagedImage
  const property defeatedImage
  const property celebratingImage

  method recoverHealth(amount) {
    health = maxHealth.min(health + 1)
  }

  method onPunch(callback) {
    _onPunch = callback
  }

  method onExitedDamaged(callback) {
    _onExitedDamaged = callback
  }

  method exitedDamaged() {
    _onExitedDamaged.apply()
  }

  method onDefeated(callback) {
    _onDefeated = callback
  }

  method defeated() {
    _onDefeated.apply()
  }

  method image() = state.image(self)

  method position() = state.position(self)

  method wasAttackedFrom(attackPosition) {
    state.wasAttackedFrom(self, attackPosition)
  }

  method punchedAt(attackPosition) {
    _onPunch.apply(attackPosition)
  }

  method dodgeLeft() {
    self.tryToChangeStateTo(new Dodging(attackPosition=left))
  }

  method dodgeRight() {
    self.tryToChangeStateTo(new Dodging(attackPosition=right))
  }

  method punchLeft() {
    self.tryToChangeStateTo(new Punching(attackPosition=left))
  }

  method punchRight() {
    self.tryToChangeStateTo(new Punching(attackPosition=right))
  }

  method won() {
    state.tryToChangeStateTo(self, new Celebrating())
  }

  method receiveDamage(amount) {
    health = 0.max(health - amount)
    if(health <= 0) {
      state.tryToChangeStateTo(self, new Defeated())
      self.defeated()
    }
  }

  method tryToChangeStateTo(newState) {
    state.tryToChangeStateTo(self, newState)
  }
}

class BoxerState {
  method enter(boxer) {}
  method exit(boxer) {}

  method canChangeTo(otherState)
  method image(boxer)
  method position(boxer) = boxer.originalPosition()
  method isIdle() = false
  method isPunching() = false
  method isDodging() = false
  method isDamaged() = false
  method isGameOver() = false
  method wasAttackedFrom(player, attackPosition) {
    player.receiveDamage(10)
    player.tryToChangeStateTo(new Damaged())
  }

  method tryToChangeStateTo(boxer, newState) {
    if(self.canChangeTo(newState)) {
      self.exit(boxer)
      boxer.state(newState)
      newState.enter(boxer)
    }
  }

  method tryToChangeToStateFromSelf(boxer, newState) {
    if(boxer.state() == self) {
      boxer.tryToChangeStateTo(newState)
    }
  }
}

class Idle inherits BoxerState {
  override method canChangeTo(otherState) = true

  override method image(character) = character.idleImage()

  override method isIdle() = true
}

class TelegraphingPunch inherits BoxerState {
  const animation
  const attackPosition
  const hitFrame = animation.framesCount() - 1
  const invincibilityFrames = []
  var attackFinished = false

  override method canChangeTo(otherState) = attackFinished or otherState.isDamaged() or otherState.isGameOver()

  override method enter(boxer) {
    animation.start()
    animation.onFrame({ frame => if(frame == hitFrame) {
      boxer.punchedAt(attackPosition)
    }})
    animation.onFinished({
      attackFinished = true
      self.tryToChangeStateTo(boxer, new Idle())
    })
  }

  override method wasAttackedFrom(player, anAttackPosition) {
    const isInvincible = invincibilityFrames.contains(animation.frame())
    if(!isInvincible){
      super(player, anAttackPosition)
    }
  }

  override method exit(boxer) {
    animation.stop()
  }

  override method image(boxer) = animation.image()
}

class Punching inherits BoxerState {
  const attackPosition

  override method canChangeTo(otherState) = otherState.isIdle() or otherState.isDamaged() or otherState.isGameOver()

  override method enter(boxer) {
    boxer.punchedAt(attackPosition)
    game.schedule(300, {
      self.tryToChangeToStateFromSelf(boxer, new Idle())
    })
  }

  override method image(boxer) {
    if(attackPosition == left) {
      return boxer.punchLeftImage()
    }
    if(attackPosition == right) {
      return boxer.punchRightImage()
    }
    return ""
  }
  override method isPunching() = true

}

class Dodging inherits BoxerState {
  const attackPosition

  override method canChangeTo(otherState) = otherState.isIdle() or otherState.isPunching() or otherState.isDamaged() or otherState.isGameOver()

  override method enter(boxer) {
    game.schedule(1000, { self.tryToChangeToStateFromSelf(boxer, new Idle()) })
  }

  override method image(boxer) {
    if(attackPosition == left) {
      return boxer.dodgeLeftImage()
    }
    if(attackPosition == right) {
      return boxer.dodgeRightImage()
    }
    return ""
  }

  override method position(boxer) {
    if(attackPosition == left) {
      return super(boxer).left(5)
    }
    if(attackPosition == right) {
      return super(boxer).right(5)
    }
    return super(boxer)
  }

  override method wasAttackedFrom(player, anAttackPosition) {
    if(anAttackPosition == attackPosition) {
      super(player, anAttackPosition)
    }
  }

  override method isDodging() = true
}

class Damaged inherits BoxerState {
  var isDizzy = true
  override method canChangeTo(otherState) = not isDizzy or otherState.isGameOver()

  override method enter(boxer) {
    game.schedule(1000, {
      isDizzy = false
      self.tryToChangeToStateFromSelf(boxer, new Idle())
      boxer.exitedDamaged()
    })
  }

  override method image(boxer) = boxer.damagedImage()
  method isDamaged() = true
}

class Defeated inherits BoxerState {
  override method canChangeTo(otherState) = false
  override method image(boxer) = boxer.defeatedImage()
  override method isGameOver() = true
}

class Celebrating inherits BoxerState {
  override method canChangeTo(otherState) = false
  override method image(boxer) = boxer.celebratingImage()
  override method isGameOver() = true
}
