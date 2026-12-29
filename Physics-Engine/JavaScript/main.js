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
function iterRun(iterable, method) {
    for (let i = 0; i < iterable.length; i++) {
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
        scrollx -= (mouse.sx - mouse.last.x) / zoom
        scrolly += (mouse.sy - mouse.last.y) / zoom
        updateScreen()
    }
    while (nextFrame < time) nextFrame += 1000 / fpsLimit
    mouse.tick()
    for (let i = 0; i < ticksPerSecond / fpsLimit; i++) {
        ticks++
        ticksThisSecond++
        iterRun(surfaces, 'tick')
        iterRun(balls, 'addBoundingBox')
        iterRun(surfaces, 'addBoundingBox')
        iterRun(balls, 'calculateForces')
        iterRun(balls, 'move')
        if (time > nextFrame) { break }
    }
    iterRun(surfaces, 'draw')
    iterRun(connections, 'draw')
    mouse.drawConnections()
    iterRun(balls, 'draw')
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
let ballStats = {
    'black': { size: 16, mass: 10, maxConnectionLen: 150, maxConnections: 2, minConnections: 2, detachable: false, connectionStrength: 1.5, connectionDamp: 1 },
    'white': { size: 17, mass: 12, maxConnectionLen: 150, maxConnections: 2, minConnections: 2, detachable: false, connectionStrength: 2.5, connectionDamp: 1.5 },
    'green': { size: 16, mass: 8, maxConnectionLen: 150, maxConnections: 3, minConnections: 2, detachable: true, connectionStrength: 1.5, connectionDamp: 1.5 },
}
class Ball {
    constructor(x, y, type = 'black') {
        this.x = x;
        this.y = y;
        this.type = type;
        this.vx = 0;
        this.vy = 0;
        let stats = ballStats[type] || ballStats.black
        this.size = stats.size;
        this.mass = stats.mass;
        this.maxConnectionLen = stats.maxConnectionLen
        this.maxConnections = stats.maxConnections
        this.minConnections = stats.minConnections
        this.detachable = stats.detachable
        this.dragged = false;
        this.force = { x: 0, y: 0 }
        this.bound = { left: 0, right: 0, up: 0, down: 0 }
        this.lastBound = { left: 0, right: 0, up: 0, down: 0 }
        this.tempBound = { left: 0, right: 0, up: 0, down: 0 }
        this.connections = []
    }
    addBoundingBox() {
        const { x, y, size, bound, lastBound, connections } = this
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
        if (mouse.draggedBall == this && !connections.length) {
            lastBound.left = left
            lastBound.right = left
            lastBound.up = down
            lastBound.down = down
            return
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
    inTriangle() {
        let { x, y } = this
        for (let i = 0; i < triangles.length; i++) {
            let { a, b, c } = triangles[i]
            if (!a.connectedTo(b) || !b.connectedTo(c) || !c.connectedTo(a)) {
                triangles.splice(i, 1)
            }
            let denom = (b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y)
            if (denom == 0) continue
            let alpha = ((b.y - c.y) * (x - c.x) + (c.x - b.x) * (y - c.y)) / denom
            let beta = ((c.y - a.y) * (x - c.x) + (a.x - c.x) * (y - c.y)) / denom
            let gamma = 1.0 - alpha - beta;
            let triangleRange = 35
            let closestAB = pointProjSegment(x, y, a.x, a.y, b.x, b.y)
            let distanceAB = norm(x, y, closestAB.x, closestAB.y)
            let closestBC = pointProjSegment(x, y, b.x, b.y, c.x, c.y)
            let distanceBC = norm(x, y, closestBC.x, closestBC.y)
            let closestCA = pointProjSegment(x, y, c.x, c.y, a.x, a.y)
            let distanceCA = norm(x, y, closestCA.x, closestCA.y)
            if (
                alpha >= 0 && beta >= 0 && gamma >= 0 ||
                min(distanceAB, distanceBC, distanceCA) <= sq(triangleRange)
            ) {
                return true
            }
        }
        return false
    }
    remove() {
        let { connections } = this
        for (let i = 0; i < balls.length; i++) {
            if (balls[i] == this) {
                balls.splice(i, 1)
            }
        }
        while (connections.length) {
            connections[0].remove()
        }
    }
    connectedTo(other) {
        for (let connection of this.connections) {
            if (connection.other(this) == other) return true
        }
        return false
    }
    calculateForces() {
        const { x, y, vx, vy, size, mass, bound, connections } = this
        let dragged = mouse.draggedBall == this && !connections.length
        let force = this.force
        force.x = 0
        force.y = 0

        if (!dragged) {
            force.x += gravity.x * mass
            force.y += gravity.y * mass
        } else {
            let followK = 40 * mass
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

        // connections
        for (let connection of connections) {
            let other = connection.other(this)
            let dx = x - other.x
            let dy = y - other.y
            let distance = dist(x, y, other.x, other.y)
            let stretch = connection.length - distance
            if (distance == 0) {
                force.x += random(-1, 1)
                continue
            }
            let nx = dx / distance
            let ny = dy / distance
            let rvx = vx - other.vx
            let rvy = vy - other.vy
            let rv = rvx * nx + rvy * ny
            let fnet = stretch * connection.strength - connection.damp * rv
            force.x += fnet * nx
            force.y += fnet * ny
        }
        //air resistance
        let rvx = vx - wind.vx
        let rvy = vy - wind.vy
        let rvmag = dist(rvx, rvy)
        force.x -= wind.drag * rvmag * rvx
        force.y -= wind.drag * rvmag * rvy
        this.force = force
    }
    move() {
        let { x, y, vx, vy, size, mass, force, connections } = this

        if (mouse.draggedBall == this && !connections.length) {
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
        const { x, y, size, type } = this
        let { left, right, up, down } = screen
        if (x + size < left || x - size > right || y - size > up || y + size < down) return

        save()
        scroll()
        beginPath()
        if (type == 'black') {
            arc(x, y, size, 0, 2 * pi);
            fillStyle = "#111"
            fill()
        }
        if (type == 'white') {
            arc(x, y, size, 0, 2 * pi);
            fillStyle = '#eee'
            fill();
            beginPath()
            arc(x, y, size * 0.8, 0, 2 * pi);
            fillStyle = '#fff'
            fill();
        }
        if (type == 'green') {
            arc(x, y, size, 0, 2 * pi);
            fillStyle = '#00990f'
            fill();
            beginPath()
            arc(x, y, size * 0.8, 0, 2 * pi);
            fillStyle = '#01a011'
            fill();
        }

        restore()
    }
}

function ball(...args) {
    let b = new Ball(...args)
    balls.push(b)
    return b
}

function createSquare(x, y, type = 'black') {
    let square = [ball(x, y, type), ball(x, y + 100, type), ball(x + 100, y, type), ball(x + 100, y + 100, type)]
    for (let i = 0; i < square.length - 1; i++) {
        for (let j = i + 1; j < square.length; j++) {
            connect(square[i], square[j])
        }
    }
}

let connections = []
let triangles = []
class Connection {
    constructor(a, b, ballConnection) {
        this.a = a
        this.b = b
        this.length = dist(a.x, a.y, b.x, b.y)
        this.type = ballConnection?.type || a.type
        this.ballConnection = ballConnection
        let stats = ballStats[this.type] || ballStats.black
        this.strength = stats.connectionStrength
        this.damp = stats.connectionDamp
    }
    other(ball) {
        if (this.a == ball) return this.b
        return this.a
    }
    remove() {
        let { a, b, ballConnection } = this
        for (let i = 0; i < a.connections.length; i++) {
            if (a.connections[i] == this) {
                a.connections.splice(i, 1)
            }
        }
        for (let i = 0; i < b.connections.length; i++) {
            if (b.connections[i] == this) {
                b.connections.splice(i, 1)
            }
        }
        for (let i = 0; i < connections.length; i++) {
            if (connections[i] == this) {
                connections.splice(i, 1)
            }
        }
        if (ballConnection) {
            ballConnection.x = (a.x+b.x)/2
            ballConnection.y = (a.y+b.y)/2
            balls.push(ballConnection)
        }
    }
    draw() {
        let { a, b, type } = this
        save()
        scroll()
        lineWidth = 10
        if (type == 'black') {
            strokeStyle = '#333'
        }
        if (type == 'white') {
            strokeStyle = 'rgba(255,255,255,0.7)'
        }
        if (type == 'green') {
            strokeStyle = '#029f12'
        }
        beginPath()
        moveTo(a.x, a.y)
        lineTo(b.x, b.y)
        stroke()
        restore()
    }
}
class Triangle {
    constructor(a, b, c) {
        this.a = a
        this.b = b
        this.c = c
    }
}
function connect(a, b, c) {
    let connection = new Connection(a, b, c)
    connections.push(connection)
    a.connections.push(connection)
    b.connections.push(connection)
    for (let c1 of a.connections) {
        let other = c1.other(a)
        for (let c2 of b.connections) {
            let other2 = c2.other(b)
            if (other == other2) {
                triangles.push(new Triangle(a, b, other))
            }
        }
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

createSquare(100, 100)

for (let i = 0; i < 3; i++) {
    ball(randfloat(-200, 200), randfloat(30, 200))
}

// surfaces.push(new Surface(0, 0, 0, 0, "spin"))
// surfaces.push(new Surface(0, 0, 0, 0, "rspin"))
surfacePath(-500, 300, -500, 0, 500, 0, 1000, 200, 20000, 200)

class Mouse {
    constructor() {
        this.sx = 0
        this.sy = 0
        this.x = 0
        this.y = 0
        this[0] = false
        this[1] = false
        this[2] = false
        this.last = { x: 0, y: 0, 0: 0, 1: 0, 2: 0 }
        this.lastx = 0
        this.lasty = 0
        this.path = []
        this.closestBall = null
        this.draggedBall = null
        this.throwPath = []
    }
    findConnections() {
        let { draggedBall } = this
        if (!draggedBall || draggedBall.inTriangle()) return []
        let { x, y, maxConnectionLen, minConnections, maxConnections } = draggedBall
        let left = floor((x - maxConnectionLen) / boundingBoxSize)
        let right = floor((x + maxConnectionLen) / boundingBoxSize) + 1
        let down = floor((y - maxConnectionLen) / boundingBoxSize)
        let up = floor((y + maxConnectionLen) / boundingBoxSize) + 1
        seenId++
        let closestBalls = []
        for (let i = left; i < right; i++) {
            for (let j = down; j < up; j++) {
                let cell = boundingBoxes[j]?.[i]
                if (!cell) continue
                for (let ball of cell) {
                    if (ball.seen == seenId || !(ball instanceof Ball) || ball.connections.length == 0) continue
                    ball.seen = seenId
                    closestBalls.push(ball)
                }
            }
        }
        closestBalls = closestBalls.filter(b => norm(b.x, b.y, x, y) <= sq(maxConnectionLen)).sort((a, b) => norm(a.x, a.y, x, y) - norm(b.x, b.y, x, y))
        if (closestBalls.length >= 2) {
            for (let i = 0; i < closestBalls.length - 1; i++) {
                for (let j = i + 1; j < closestBalls.length; j++) {
                    let b1 = closestBalls[i]
                    let b2 = closestBalls[j]
                    if (abs(atan2(b1.y - draggedBall.y, b1.x - draggedBall.x) - atan2(draggedBall.y - b2.y, draggedBall.x - b2.x)) < pi / 4 && dist(b1.x, b1.y, b2.x, b2.y) < draggedBall.maxConnectionLen * 1.5) {
                        let returnVal = [b1, b2]
                        returnVal.lineConnection = true
                        return returnVal
                    }
                }
            }
        }
        if (closestBalls.length < minConnections) return []
        return closestBalls.slice(0, maxConnections)

    }
    tick() {
        let { sx, sy, path, last, draggedBall, throwPath } = this
        this.x = screenToWorld(sx, sy).x
        this.y = screenToWorld(sx, sy).y
        let { x: x, y: y } = this

        for (let i = 0; i < 10; i++) {
            if (path.length > 1) path.shift()
        }
        if (path.length < 1) path.push([x, y])
        let [pathx, pathy] = path.at(-1)
        let d = _ => dist(pathx, pathy, x, y)
        let step = 2 / zoom
        while (d() > step) {
            pathx += (x - pathx) / d() * step
            pathy += (y - pathy) / d() * step
            path.push([pathx, pathy])
        }
        path.push([x, y])
        while (path.length > 100) path.shift()

        throwPath.push({ x: x, y: y, t: time })
        while (time - throwPath[0].t > 100) {
            throwPath.shift()
        }

        let closest = 1e9
        let closestBall = null
        let grabRange = 50 / zoom
        let left = floor((x - grabRange) / boundingBoxSize)
        let right = floor((x + grabRange) / boundingBoxSize) + 1
        let down = floor((y - grabRange) / boundingBoxSize)
        let up = floor((y + grabRange) / boundingBoxSize) + 1
        seenId++
        for (let i = left; i < right; i++) {
            for (let j = down; j < up; j++) {
                let cell = boundingBoxes[j]?.[i]
                if (!cell) continue
                for (let ball of cell) {
                    if (ball.seen == seenId || !(ball instanceof Ball) || !ball.detachable && ball.connections.length) continue
                    ball.seen = seenId
                    let d = norm(x, y, ball.x, ball.y)
                    if (d < min(closest, sq(grabRange))) {
                        closest = d
                        closestBall = ball
                    }
                }
            }
        }
        if (draggedBall && draggedBall.connections.length && norm(draggedBall.x, draggedBall.y, x, y) > sq(50 / zoom)) {
            while (draggedBall.connections.length) {
                draggedBall.connections[0].remove()
            }
        }
        if (mouse[0] && !draggedBall) {
            this.draggedBall = closestBall
        } else if (!mouse[0] && draggedBall) {
            if (!draggedBall.connections.length) {
                closestBall = draggedBall
                let connections = this.findConnections()
                if (connections.lineConnection) {
                    connect(connections[0], connections[1], draggedBall)
                    draggedBall.remove()
                } else {
                    for (let connection of connections) {
                        connect(draggedBall, connection)
                    }
                }
                if (throwPath.length && !draggedBall.connections.length) {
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
            }
            this.draggedBall = null
        }

        this.closestBall = closestBall
        last.x = sx
        last.y = sy
        last[0] = this[0]
        last[1] = this[1]
        last[2] = this[2]
    }
    draw() {
        const { closestBall, path, draggedBall } = this

        save()
        scroll()
        if (closestBall || draggedBall) {
            const { x, y } = draggedBall || closestBall
            let angle = time / 1000
            translate(x, y)
            fillStyle = '#000'
            strokeStyle = '#fff'
            lineCap = 'round'
            lineWidth = 2;
            for (let j = 0; j < (draggedBall && !draggedBall.connections.length ? 2 : 1); j++) {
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
                fill()
                stroke()
                scroll()
                translate(mouse.x, mouse.y)
                if (norm(mouse.x, mouse.y, x, y) < 1) break
                fillStyle = 'rgba(0,0,0,0.4)'
                strokeStyle = '#BBB'
            }
        } else {
            if (path.length === 2 && path[0][0] === path[1][0] && path[0][1] === path[1][1]) {
                beginPath()
                arc(this.x, this.y, 9.5, 0, 2 * pi)
                fillStyle = '#000'
                fill()
                strokeStyle = '#fff'
                lineWidth = 1
                stroke()
                restore()
                return
            }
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
    drawConnections() {
        let { draggedBall } = this
        if (!draggedBall || draggedBall.connections.length) return
        let { x, y, maxConnectionLen } = draggedBall
        let connections = this.findConnections()
        save()
        scroll()
        beginPath()
        let thickness = 10
        if (connections.lineConnection) {
            let { x: x1, y: y1 } = connections[0]
            let { x: x2, y: y2 } = connections[1]
            moveTo(x1, y1)
            lineTo(x2, y2)
            thickness = min(thickness, 50 * (1 - dist(x1, y1, x2, y2) / maxConnectionLen / 1.5))
        } else {
            for (let connection of connections) {
                moveTo(x, y)
                lineTo(connection.x, connection.y)
                thickness = min(thickness, 50 * (1 - dist(x, y, connection.x, connection.y) / maxConnectionLen))
            }
        }
        lineWidth = thickness + 1
        strokeStyle = '#fff'
        globalAlpha = thickness / 20 + 0.1
        stroke()
        restore()
    }
}
let mouse = new Mouse()
resize()
updateScreen()
document.body.style.cursor = 'none'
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
addEventListener('keydown', e => {
    if (!Object.keys(ballStats)[parseInt(e.key) - 1]) return
    ball(mouse.x, mouse.y, Object.keys(ballStats)[parseInt(e.key) - 1])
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
