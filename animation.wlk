import wollok.game.*

class Animation {
    const images = []
    var frame = 0
    const loop = true
    const framesPerSecond = 12
    var _onFrame = { frameNumber => }
    var _onFinished = { }
    var finished = false

    method frame() = frame

    method framesCount() = images.size()

    method onFinished(callback) {
        _onFinished = callback
    }
 
    method onFrame(callback) {
        _onFrame = callback
    }

    method advanceFrame() {
        if(finished) {
            return
        }

        const nextFrame = if(loop) (frame + 1) % self.framesCount() else (frame + 1).min(self.framesCount() - 1)

        if(!loop && frame == self.lastFrame()) {
            finished = true
            _onFinished.apply()
        }
        if(frame != nextFrame) {
            frame = nextFrame
            _onFrame.apply(frame)
        }
    }

    method lastFrame() = self.framesCount() - 1

    method image() = images.get(frame)

    method start() {
        game.onTick(1000 / framesPerSecond, "advanceFrame", { self.advanceFrame() })
    }

    method stop() {
        finished = true
    }
}

object animation {
    method withImages(images) {
        const animation = new Animation(images=images)
        animation.start()
        return animation
    }
}
