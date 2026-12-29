let canvas = document.getElementById('canvas')
let ctx = canvas.getContext('2d')

function exposeObject(source, target = globalThis) {
    if (source == null || target == null) return target

    source = Object(source)
    target = Object(target)
    let seen = new Set()
    for (let proto = source; proto && proto !== Object.prototype; proto = Object.getPrototypeOf(proto)) {
        for (let key of Object.getOwnPropertyNames(proto)) {
            if (key == 'constructor' || seen.has(key)) continue
            seen.add(key)

            let targetDescriptor = Object.getOwnPropertyDescriptor(target, key)
            if (targetDescriptor && !targetDescriptor.configurable) continue

            let descriptor = Object.getOwnPropertyDescriptor(proto, key)
            if (!descriptor) continue

            if ('value' in descriptor && typeof descriptor.value == 'function') {
                Object.defineProperty(target, key, {
                    value: source[key].bind(source),
                    writable: true,
                    configurable: true
                })
            } else {
                Object.defineProperty(target, key, {
                    get() {
                        return source[key]
                    },
                    set(value) {
                        source[key] = value
                    },
                    configurable: true
                })
            }
        }
    }

    return target
}

exposeObject(ctx)
exposeObject(Math)
let gravity = { x: 0, y: -0.25 }
let wind = { vx: 0, vy: 0, drag: 0.001 }
const pi = PI
Object.defineProperty(window, 'time', { get() { return performance.now() } })
function resize() {
    canvas.width = window.innerWidth;
    canvas.height = window.innerHeight;
}

let scrollx = parseFloat(localStorage.scrollx) || 0;
let scrolly = parseFloat(localStorage.scrolly) || 0;
let screen = { left: 0, right: 0, up: 0, down: 0 }
let zoom = parseFloat(localStorage.zoom) || 1;
function scroll(relative = false) {
    if (relative) {
        transform(zoom, 0, 0, -zoom, -scrollx * zoom + canvas.width * zoom / 2, scrolly * zoom + canvas.height * zoom / 2);
    } else {
        setTransform(zoom, 0, 0, -zoom, -scrollx * zoom + canvas.width * zoom / 2, scrolly * zoom + canvas.height * zoom / 2);
    }
}
function worldToScreen(x, y) {
    return { x: x * zoom - scrollx * zoom + canvas.width * zoom / 2, y: -y * zoom + scrolly * zoom + canvas.height * zoom / 2 }
}
function screenToWorld(x, y) {
    return { x: (x + scrollx * zoom - canvas.width * zoom / 2) / zoom, y: -(y - scrolly * zoom - canvas.height * zoom / 2) / zoom };
}
function dist(a, b, c = 0, d = 0) {
    return norm(a, b, c, d) ** 0.5
}
function norm(a, b, c = 0, d = 0) {
    return sq(a - c) + sq(b - d)
}
function sq(a) {
    return a * a
}
function clamp(value, lower, upper) {
    return max(lower, min(upper, value))
}
let pointProjSegmentReturn = { x: 0, y: 0, t: 0 }
function pointProjSegment(x, y, x1, y1, x2, y2) {
    let t = ((x - x1) * (x2 - x1) + (y - y1) * (y2 - y1)) / norm(x1, y1, x2, y2)
    if (t < 0) t = 0;
    if (t > 1) t = 1;
    pointProjSegmentReturn.x = x1 + t * (x2 - x1)
    pointProjSegmentReturn.y = y1 + t * (y2 - y1)
    pointProjSegmentReturn.t = t
    return pointProjSegmentReturn
}
function randfloat(...args) {
    if (args.length == 1) {
        return random() * args[0]
    }
    if (args.length == 2) {
        return random() * (args[1] - args[0]) + args[0]
    }
}
function randint(...args) {
    return floor(random(...args))
}
function transferBound(from, to) {
    to.left = from.left
    to.right = from.right
    to.up = from.up
    to.down = from.down
}
function iterRun(iterable,method) {
    for (let i =0;i<iterable.length;i++) {
        iterable[i][method]()
    }
}
function updateScreen() {
    let topleft = screenToWorld(0, 0)
    let bottomright = screenToWorld(canvas.width, canvas.height)
    screen.left = topleft.x
    screen.up = topleft.y
    screen.right = bottomright.x
    screen.down = bottomright.y
}

let fpsLimit = 60
let nextFrame = time
let ticksPerSecond = 1800;
let dt = 60 / ticksPerSecond
let simulationSpeed = 0
let ticksThisSecond = 0
let ticks = 0

function animationFrame() {
    save()
    resetTransform();
    fillStyle = '#999'
    fillRect(0, 0, canvas.width, canvas.height);
    restore()
    if (mouse[1] || mouse[0] && !mouse.closestBall && !mouse.draggedBall) {
        scrollx -= (mouse.sx - mouse.lastx) / zoom
        scrolly += (mouse.sy - mouse.lasty) / zoom
        updateScreen()
    }
    while (nextFrame < time) nextFrame += 1000 / fpsLimit
    mouse.tick()
    for (let i = 0; i < ticksPerSecond / fpsLimit; i++) {
        ticks++
        ticksThisSecond++
        iterRun(surfaces,'tick')
        iterRun(balls,'addBoundingBox')
        iterRun(surfaces,'addBoundingBox')
        iterRun(balls,'calculateForces')
        iterRun(balls,'move')
        if (time > nextFrame) { break }
    }
    iterRun(balls,'draw')
    iterRun(surfaces,'draw')
    mouse.draw()
    resetTransform()
    save()
    textAlign = 'right'
    font = 'Bold 30px sans-serif'
    fillStyle = '#000'
    fillText(floor(simulationSpeed * 100) + "%", canvas.width, canvas.height - 17)
    restore()
    if (time < nextFrame) {
        setTimeout(animationFrame, nextFrame - time)
    } else {
        requestAnimationFrame(animationFrame)
    }
}
requestAnimationFrame(animationFrame)
setInterval(_ => {
    simulationSpeed = ticksThisSecond / ticksPerSecond
    ticksThisSecond = 0
}, 1000)
let boundingBoxes = {}
let boundingBoxSize = 50
let balls = []
let seenId = 0
class Ball {
    constructor(x, y, type) {
        this.x = x;
        this.y = y;
        this.type = type;
        this.vx = 0;
        this.vy = 0;
        this.size = 20;
        this.mass = 10;
        this.dragged = false;
        this.force = { x: 0, y: 0 }
        this.bound = { left: 0, right: 0, up: 0, down: 0 }
        this.lastBound = { left: 0, right: 0, up: 0, down: 0 }
        this.tempBound = { left: 0, right: 0, up: 0, down: 0 }
    }
    addBoundingBox() {
        const { x, y, size, bound, lastBound } = this
        transferBound(this.boundsAt(x, y), bound)
        let { left, right, up, down } = bound
        let { left: left1, right: right1, up: up1, down: down1 } = lastBound
        if (left == left1 && right == right1 && up == up1 && down == down1 && mouse.draggedBall != this) return
        for (let i = left1; i < right1; i++) {
            for (let j = down1; j < up1; j++) {
                if (!boundingBoxes[j]?.[i]) continue
                boundingBoxes[j][i].delete(this)
                let row = boundingBoxes[j]
                let cell = row?.[i]
                if (!cell) continue
                if (cell.size === 0) {
                    delete row[i]

                    let rowEmpty = true
                    for (let key in row) {
                        rowEmpty = false
                        break
                    }
                    if (rowEmpty) {
                        delete boundingBoxes[j]
                    }
                }
            }
        }
        if (mouse.draggedBall == this) return
        for (let i = left; i < right; i++) {
            for (let j = down; j < up; j++) {
                if (!boundingBoxes[j]) boundingBoxes[j] = {}
                if (!boundingBoxes[j][i]) boundingBoxes[j][i] = new Set()
                boundingBoxes[j][i].add(this)
            }
        }
        transferBound(bound, lastBound)
    }
    boundsAt(x, y) {
        let { tempBound: bound, size } = this
        bound.left = floor((x - size) / boundingBoxSize)
        bound.right = floor((x + size) / boundingBoxSize) + 1
        bound.up = floor((y + size) / boundingBoxSize) + 1
        bound.down = floor((y - size) / boundingBoxSize)
        return bound
    }
    collidesWithSurfaceAt(x, y) {
        seenId++
        let { left, right, up, down } = this.boundsAt(x, y)
        for (let i = left; i < right; i++) {
            for (let j = down; j < up; j++) {
                let cell = boundingBoxes[j]?.[i]
                if (!cell) continue
                for (let other of cell) {
                    if (other.seen == seenId) continue
                    other.seen = seenId
                    if (other instanceof Surface) {
                        const { x1, y1, x2, y2 } = other
                        let { x: sx, y: sy } = pointProjSegment(x, y, x1, y1, x2, y2)
                        if (norm(x, y, sx, sy) < sq(this.size)) {
                            return true
                        }
                    }
                }
            }
        }
        return false
    }
    calculateForces() {
        const { x, y, vx, vy, size, mass, bound } = this
        let dragged = mouse.draggedBall == this
        let force = this.force
        force.x = 0
        force.y = 0

        if (!dragged) {
            force.x += gravity.x * mass
            force.y += gravity.y * mass
        } else {
            let followK = 80 * mass
            let followC = 2 * sqrt(followK * mass)

            let mag = max(1e-6, dist(x, y, mouse.x, mouse.y))
            force.x = (mouse.x - x) / mag * followK - vx * followC
            force.y = (mouse.y - y) / mag * followK - vy * followC

        }
        let { left, right, up, down } = bound
        seenId++
        for (let i = left; i < right; i++) {
            for (let j = down; j < up; j++) {
                let cell = boundingBoxes[j]?.[i]
                if (!cell) continue
                for (let other of cell) {
                    if (dragged && !(other instanceof Surface)) continue
                    if (other == this || other.seen == seenId) continue
                    other.seen = seenId

                    if (other instanceof Surface) { // surface collision
                        const { x1, y1, x2, y2, vx1, vy1, vx2, vy2 } = other

                        let { x: sx, y: sy, t: t } = pointProjSegment(x, y, x1, y1, x2, y2)
                        let dx = x - sx
                        let dy = y - sy
                        if (sq(size) - norm(x, y, sx, sy) <= 0) continue
                        let surfacevx = vx1 * (1 - t) + vx2 * t
                        let surfacevy = vy1 * (1 - t) + vy2 * t
                        let distance = dist(x, y, sx, sy)
                        let inside = size - distance
                        if (distance == 0) {
                            force.x += random(-1, 1)
                            continue
                        }
                        let nx = dx / distance
                        let ny = dy / distance
                        let rvx = vx - surfacevx
                        let rvy = vy - surfacevy
                        let rv = rvx * nx + rvy * ny
                        let k = mass * 100; // wall stiffness
                        let fnet = max(0, inside * k - 0.5 * (mass * k) ** 0.5 * rv)
                        force.x += fnet * nx
                        force.y += fnet * ny

                        // friction
                        let fc = 0.2 // friction coefficient
                        let tx = -ny
                        let ty = nx
                        let tv = rvx * tx + rvy * ty
                        let frictionLimit = fc * max(0, fnet) // fnet is the normal force
                        let frictionForce = min(abs(tv) * mass / dt, frictionLimit)
                        force.x -= sign(tv) * frictionForce * tx
                        force.y -= sign(tv) * frictionForce * ty
                        continue
                    }

                    if (other instanceof Ball) { // ball collisions
                        let dx = x - other.x
                        let dy = y - other.y
                        if (sq(size + other.size) - norm(x, y, other.x, other.y) <= 0) continue
                        let distance = dist(x, y, other.x, other.y)
                        let inside = size + other.size - distance
                        if (distance == 0) {
                            force.x += random(-1, 1)
                            continue
                        }
                        let nx = dx / distance
                        let ny = dy / distance
                        let rvx = vx - other.vx
                        let rvy = vy - other.vy
                        let rv = rvx * nx + rvy * ny
                        let k = 3; // ball stiffness
                        let fnet = max(0, inside * k - 1 * (mass * k) ** 0.5 * rv)
                        force.x += fnet * nx
                        force.y += fnet * ny
                        continue
                    }
                }
            }
        }
        // for (let other of possibleCollisions) {

        // }
        //air resistance
        let rvx = vx - wind.vx
        let rvy = vy - wind.vy
        let rvmag = dist(rvx, rvy)
        force.x -= wind.drag * rvmag * rvx
        force.y -= wind.drag * rvmag * rvy
        this.force = force
    }
    move() {
        let { x, y, vx, vy, size, mass, force } = this

        if (mouse.draggedBall == this) {
            let collisionTicks = false
            for (let i = 0; i < 500; i++) {
                if (this.collidesWithSurfaceAt(x, y)) {
                    collisionTicks = true
                }
                let dx = mouse.x - x
                let dy = mouse.y - y
                let distance = dist(dx, dy)
                if (distance <= 1e-6 && !collisionTicks) break

                if (!collisionTicks) {
                    let step = min(size, distance)
                    let nextx = x + dx / distance * step
                    let nexty = y + dy / distance * step
                    if (!this.collidesWithSurfaceAt(nextx, nexty)) {
                        x = nextx
                        y = nexty
                        continue
                    }
                    collisionTicks = true
                }

                let lastx = x
                let lasty = y
                this.x = x
                this.y = y
                this.vx = vx
                this.vy = vy
                this.addBoundingBox()
                this.calculateForces()
                force = this.force
                vx += force.x / mass * dt
                vy += force.y / mass * dt
                x += vx * dt
                y += vy * dt
                if (norm(x, y, lastx, lasty) < sq(dt / 10)) break
            }
            if (!collisionTicks) {
                vx = 0
                vy = 0
            }
        } else {
            vx += force.x / mass * dt
            vy += force.y / mass * dt
            x += vx * dt
            y += vy * dt
        }

        this.x = x
        this.y = y
        this.vx = vx
        this.vy = vy
    }
    draw() {
        const { x, y, size } = this
        let { left, right, up, down } = screen
        if (x + size < left || x - size > right || y - size > up || y + size < down) return

        save()
        scroll()
        beginPath()
        arc(x, y, size, 0, 2 * pi);
        fillStyle = "#000"
        fill();
        restore()
    }
}
class Surface {
    constructor(x1, y1, x2, y2, id = randint(0, 1e12)) {
        this.x1 = x1;
        this.y1 = y1;
        this.x2 = x2;
        this.y2 = y2;
        this.id = id
        this.vx1 = 0;
        this.vy1 = 0;
        this.vx2 = 0;
        this.vy2 = 0;
        this.bound = { left: 0, right: 0, up: 0, down: 0 }
        this.lastBound = { left: 0, right: 0, up: 0, down: 0 }
        this.tempBound = { left: 0, right: 0, up: 0, down: 0 }
    }
    addBoundingBox() {
        let { x1, y1, x2, y2, bound, lastBound } = this

        transferBound(this.boundsAt(), bound)
        let { left, right, up, down } = bound
        let { left: left1, right: right1, up: up1, down: down1 } = lastBound
        if (left == left1 && right == right1 && up == up1 && down == down1) return
        for (let i = left1; i < right1; i++) {
            for (let j = down1; j < up1; j++) {
                if (!boundingBoxes[j]?.[i]) continue
                boundingBoxes[j][i].delete(this)
                let row = boundingBoxes[j]
                let cell = row?.[i]
                if (!cell) continue
                if (cell.size === 0) {
                    delete row[i]

                    let rowEmpty = true
                    for (let key in row) {
                        rowEmpty = false
                        break
                    }
                    if (rowEmpty) {
                        delete boundingBoxes[j]
                    }
                }
            }
        }
        for (let i = left; i < right; i++) {
            for (let j = down; j < up; j++) {
                if (!boundingBoxes[j]) boundingBoxes[j] = {}
                if (!boundingBoxes[j][i]) boundingBoxes[j][i] = new Set()
                boundingBoxes[j][i].add(this)
            }
        }
        transferBound(bound, lastBound)
    }
    boundsAt() {
        let { x1, y1, x2, y2, tempBound: bound } = this
        bound.left = floor(min(x1, x2) / boundingBoxSize)
        bound.right = floor(max(x1, x2) / boundingBoxSize) + 1
        bound.down = floor(min(y1, y2) / boundingBoxSize)
        bound.up = floor(max(y1, y2) / boundingBoxSize) + 1
        return bound
    }
    tick() {
        let { x1, y1, x2, y2, id } = this

        let spinval = ticks / ticksPerSecond * 2
        if (id == 'spin') {
            x1 = cos(spinval) * 200
            x2 = -cos(spinval) * 200
            y1 = 200 + sin(spinval) * 200
            y2 = 200 - sin(spinval) * 200
        }
        if (id == 'rspin') {
            x1 = -cos(spinval) * 200 + 400
            x2 = cos(spinval) * 200 + 400
            y1 = 200 + sin(spinval) * 200
            y2 = 200 - sin(spinval) * 200
        }

        this.vx1 = (x1 - this.x1) / dt
        this.vy1 = (y1 - this.y1) / dt
        this.vx2 = (x2 - this.x2) / dt
        this.vy2 = (y2 - this.y2) / dt
        this.x1 = x1
        this.y1 = y1
        this.x2 = x2
        this.y2 = y2
    }
    draw() {
        const { x1, y1, x2, y2 } = this

        save()
        scroll()
        beginPath();
        moveTo(x1, y1);
        lineTo(x2, y2);
        lineWidth = 2
        lineCap = 'round'
        stroke();
        // let { left, right, up, down } = this.bound
        // fillStyle = '#00ff00'
        // globalAlpha = 0.3
        // for (let i = left; i < right; i++) {
        //     for (let j = down; j < up; j++) {
        //         if (!boundingBoxes[j][i].has(this)) return
        //         fillRect(boundingBoxSize*i,boundingBoxSize*j,boundingBoxSize,boundingBoxSize)
        //     }
        // }
        restore()
    }
}
function surfacePath(...path) {
    for (let i = 0; i < path.length - 3; i += 2) {
        surfaces.push(new Surface(path[i], path[i + 1], path[i + 2], path[i + 3]))
    }
}

let surfaces = []

balls.push(new Ball(0, 120, 1))
balls.push(new Ball(0, 100, 1))
for (let i = 0; i < 300; i++) {
    balls.push(new Ball(randfloat(-200, 200), randfloat(30, 200), 1))
}

surfaces.push(new Surface(0, 0, 0, 0, "spin"))
surfaces.push(new Surface(0, 0, 0, 0, "rspin"))
surfacePath(-500, 300, -500, 0, 500, 0, 1000, 200)

class Mouse {
    constructor() {
        this.sx = 0
        this.sy = 0
        this.x = 0
        this.y = 0
        this[0] = false
        this[1] = false
        this[2] = false
        this.lastx = 0
        this.lasty = 0
        this.path = []
        this.closestBall = null
        this.draggedBall = null
        this.throwPath = []
    }
    tick() {
        let { sx, sy, path, lastx, lasty, draggedBall, throwPath } = this
        this.x = screenToWorld(sx, sy).x
        this.y = screenToWorld(sx, sy).y
        let { x: x, y: y } = this

        for (let i = 0; i < 100; i++) {
            if (path.length > 1) path.shift()
        }
        if (path.length < 1) path.push([x, y])
        let [pathx, pathy] = path.at(-1)
        let d = _ => dist(pathx, pathy, x, y)
        let step = 1 / zoom
        while (d() > step) {
            pathx += (x - pathx) / d() * step
            pathy += (y - pathy) / d() * step
            path.push([pathx, pathy])
        }
        path.push([x, y])
        while (path.length > 1000) path.shift()

        throwPath.push({ x: x, y: y, t: time })
        while (time - throwPath[0].t > 100) {
            throwPath.shift()
        }

        let closest = 1e9
        let closestBall = null
        let grabRange = 50/zoom
        let left = floor((x-grabRange) / boundingBoxSize)
        let right = floor((x+grabRange) / boundingBoxSize) + 1
        let down = floor((y-grabRange) / boundingBoxSize)
        let up = floor((y+grabRange) / boundingBoxSize) + 1
        seenId++
        for (let i = left; i < right; i++) {
            for (let j = down; j < up; j++) {
                let cell = boundingBoxes[j]?.[i]
                if (!cell) continue
                for (let ball of cell) {
                    if (ball.seen == seenId || !(ball instanceof Ball)) continue
                    ball.seen = seenId
                    let d = norm(x,y,ball.x,ball.y)
                    if (d<min(closest,sq(grabRange))) {
                        closest = d
                        closestBall = ball
                    }
                }
            }
        }
        if (mouse[0] && !draggedBall) {
            this.draggedBall = closestBall
        } else if (!mouse[0] && draggedBall) {
            if (throwPath.length) {
                let first = throwPath[0]
                let last = throwPath.at(-1)
                let dt = max(1e-6, (last.t - first.t) / 1000)
                let vx = (last.x - first.x) / dt
                let vy = (last.y - first.y) / dt
                let maxThrowSpeed = 50
                let power = 0.01
                draggedBall.vx = clamp(vx * power, -maxThrowSpeed, maxThrowSpeed)
                draggedBall.vy = clamp(vy * power, -maxThrowSpeed, maxThrowSpeed)

            }
            this.draggedBall = null
        }

        this.closestBall = closestBall
        this.lastx = sx
        this.lasty = sy
    }
    draw() {
        const { closestBall, path, draggedBall } = this

        save()
        scroll()
        if (closestBall || draggedBall) {
            const { x, y } = closestBall || draggedBall
            let angle = time / 1000
            translate(x, y)
            rotate(angle)
            beginPath()
            let orbitRadius = 20
            let base = 25
            let height = 30
            for (let i = 0; i < 4; i++) {
                rotate(pi / 2)
                moveTo(orbitRadius, 0)
                lineTo(orbitRadius + height, base / 2)
                lineTo(orbitRadius + height, -base / 2)
                lineTo(orbitRadius, 0)
            }
            fillStyle = '#000'
            fill()
            strokeStyle = '#fff'
            lineWidth = 2;
            stroke()
        } else {
            let w = 5
            lineWidth = w
            lineCap = 'round'
            strokeStyle = '#fff'
            for (let i = 1; i < path.length; i++) {
                w += 15 / (path.length - 1)
                lineWidth = w
                beginPath()
                moveTo(path[i - 1][0], path[i - 1][1])
                lineTo(path[i][0], path[i][1])
                stroke()
            }
            w = 3
            lineWidth = w
            lineCap = 'round'
            strokeStyle = '#000'
            for (let i = 1; i < path.length; i++) {
                w += 15 / (path.length - 1)
                lineWidth = w
                beginPath()
                moveTo(path[i - 1][0], path[i - 1][1])
                lineTo(path[i][0], path[i][1])
                stroke()
            }
        }
        restore()
    }
}
let mouse = new Mouse()
resize()
updateScreen()
addEventListener('resize', resize)
addEventListener('mousemove', e => {
    mouse.sx = e.clientX
    mouse.sy = e.clientY
})
addEventListener('mousedown', e => {
    e.preventDefault()
    mouse[e.button] = true
})
addEventListener('mouseup', e => {
    e.preventDefault()
    mouse[e.button] = false
})
addEventListener('contextmenu', e => {
    e.preventDefault();
})
addEventListener('beforeunload', e => {
    localStorage.zoom = zoom
    localStorage.scrollx = scrollx
    localStorage.scrolly = scrolly
})
document.addEventListener('wheel', e => {
    let o = screenToWorld(mouse.sx, mouse.sy)
    if (e.deltaY > 0) {
        zoom /= 1.2
    }
    if (e.deltaY < 0) {
        zoom *= 1.2
    }
    if (zoom > 10) zoom = 10;
    if (zoom < 1 / 10) zoom = 1 / 10
    let n = screenToWorld(mouse.sx, mouse.sy)
    scrollx -= n.x - o.x
    scrolly -= n.y - o.y
    updateScreen()
})
