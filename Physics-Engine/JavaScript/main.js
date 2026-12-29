let canvas = document.getElementById('canvas')
let ctx = canvas.getContext('2d')

function exposeContextGlobals(source, target = globalThis) {
    let seen = new Set()
    for (let proto = source; proto && proto !== Object.prototype; proto = Object.getPrototypeOf(proto)) {
        for (let key of Object.getOwnPropertyNames(proto)) {
            if (key == 'constructor' || seen.has(key)) continue
            seen.add(key)

            let globalDescriptor = Object.getOwnPropertyDescriptor(target, key)
            if (globalDescriptor && !globalDescriptor.configurable) continue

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
}

exposeContextGlobals(ctx)
let gravity = { x: 0, y: -0.25 }
let wind = { vx: 0, vy: 0, drag: 0.001 }
const pi = Math.PI
Object.defineProperty(window, 'time', { get() { return performance.now() } })
function resize() {
    canvas.width = window.innerWidth;
    canvas.height = window.innerHeight;
}

let scrollx = parseFloat(localStorage.scrollx) || 0;
let scrolly = parseFloat(localStorage.scrolly) || 0;
let zoom = parseFloat(localStorage.zoom) || 1;
function scroll(relative = false) {
    if (relative) {
        transform(zoom, 0, 0, -zoom, -scrollx * zoom + canvas.width * zoom / 2, scrolly * zoom + canvas.height * zoom / 2);
    } else {
        setTransform(zoom, 0, 0, -zoom, -scrollx * zoom + canvas.width * zoom / 2, scrolly * zoom + canvas.height * zoom / 2);
    }
}
function worldToScreen(x, y) { // world -> screen
    return { x: x * zoom - scrollx * zoom + canvas.width * zoom / 2, y: -y * zoom + scrolly * zoom + canvas.height * zoom / 2 }
}
function screenToWorld(x, y) { // screen -> world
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
function random(...args) {
    if (args.length == 1) {
        return Math.random() * args[0]
    }
    if (args.length == 2) {
        return Math.random() * (args[1] - args[0]) + args[0]
    }
}
function randint(...args) {
    return Math.floor(random(...args))
}
let fpsLimit = 60
let lastFrame = time
let ticksPerFrame = 30;
let dt = 1 / ticksPerFrame
let fps = 0
let frames = 0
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
    }
    mouse.tick()
    for (let i = 0; i < ticksPerFrame; i++) {
        ticks++
        boundingBoxes = {}
        surfaces.forEach(t => t.tick())
        balls.forEach(t => t.addBoundingBox())
        surfaces.forEach(t => t.addBoundingBox())
        balls.forEach(t => t.calculateForces())
        balls.forEach(t => t.move())
    }
    scroll()
    fillStyle = '#ff0000'
    // Object.entries(boundingBoxes).forEach(y=>{
    //     Object.keys(y[1]).forEach(x=>{
    //         fillRect(boundingBoxSize*x,boundingBoxSize*y[0],boundingBoxSize,boundingBoxSize)
    //     })
    // })
    balls.forEach(t => t.draw())
    surfaces.forEach(t => t.draw())
    mouse.draw()
    resetTransform()
    save()
    textAlign = 'right'
    font = 'Bold 30px sans-serif'
    fillStyle = '#000'
    fillText("FPS " + fps, canvas.width, canvas.height - 17)
    restore()
    setTimeout(_ => requestAnimationFrame(animationFrame), 1000 / fpsLimit - (time - lastFrame))
    if (Math.floor(time / 1000) != Math.floor(lastFrame / 1000)) {
        fps = frames
        frames = 0
    }
    frames++
    lastFrame = time
}
requestAnimationFrame(animationFrame)
let boundingBoxes = {}
let boundingBoxSize = 50
let balls = []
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
        this.bound = []
    }
    addBoundingBox() {
        const { x, y, size } = this
        let bound = []
        let left = Math.floor((x - size) / boundingBoxSize)
        let right = Math.floor((x + size) / boundingBoxSize) + 1
        let up = Math.floor((y + size) / boundingBoxSize) + 1
        let down = Math.floor((y - size) / boundingBoxSize)
        for (let i = left; i < right; i++) {
            for (let j = down; j < up; j++) {
                bound.push([i, j])
                if (!boundingBoxes[j]) boundingBoxes[j] = {}
                if (!boundingBoxes[j][i]) boundingBoxes[j][i] = []
                boundingBoxes[j][i].push(this)
            }
        }
        this.bound = bound
    }
    calculateForces() {
        const { x, y, vx, vy, size, mass, bound } = this
        let force = { x: 0, y: 0 }
        force.x += gravity.x * mass
        force.y += gravity.y * mass
        let possibleCollisions = new Set()
        for (let [i, j] of bound) {
            let cell = boundingBoxes[j]?.[i]
            if (!cell) continue
            for (let e of cell) {
                possibleCollisions.add(e)
            }
        }
        for (let other of possibleCollisions) {
            if (other == this) continue

            if (other instanceof Surface) { // surface collision
                const { x1, y1, x2, y2, vx1, vy1, vx2, vy2 } = other

                // find point on surface closest to ball
                let t = ((x - x1) * (x2 - x1) + (y - y1) * (y2 - y1)) / dist(x1, y1, x2, y2) ** 2
                if (t < 0) t = 0;
                if (t > 1) t = 1;
                let sx = x1 + t * (x2 - x1)
                let sy = y1 + t * (y2 - y1)
                let dx = x - sx
                let dy = y - sy
                if (sq(size) - norm(x, y, sx, sy) <= 0) continue
                let surfacevx = vx1*(1-t)+vx2*t
                let surfacevy = vy1*(1-t)+vy2*t
                let distance = dist(x, y, sx, sy)
                let inside = size - distance
                if (distance > 0) {
                    let nx = dx / distance
                    let ny = dy / distance
                    let rvx = vx - surfacevx
                    let rvy = vy - surfacevy
                    let rv = rvx * nx + rvy * ny
                    let k = mass * 100; // wall stiffness
                    let fnet = Math.max(0,inside * k - 0.5 * (mass * k) ** 0.5 * rv)
                    force.x += fnet * nx
                    force.y += fnet * ny

                    // friction
                    let fc = 0.2 // friction coefficient
                    let tx = -ny
                    let ty = nx
                    let tv = rvx * tx + rvy * ty
                    let frictionLimit = fc * Math.max(0, fnet) // fnet is the normal force
                    let frictionForce = Math.min(Math.abs(tv) * mass / dt, frictionLimit)
                    force.x -= Math.sign(tv) * frictionForce * tx
                    force.y -= Math.sign(tv) * frictionForce * ty
                } else {
                    force.x += random(-1, 1)
                }
                continue
            }

            if (other instanceof Ball) { // ball collisions
                let dx = x - other.x
                let dy = y - other.y
                if (sq(size + other.size) - norm(x, y, other.x, other.y) <= 0) continue
                let distance = dist(x, y, other.x, other.y)
                let inside = size + other.size - distance
                if (distance > 0) {
                    let nx = dx / distance
                    let ny = dy / distance
                    let rvx = vx - other.vx
                    let rvy = vy - other.vy
                    let rv = rvx * nx + rvy * ny
                    let k = 3; // ball stiffness
                    let fnet = Math.max(0,inside * k - 1 * (mass * k) ** 0.5 * rv)
                    force.x += fnet * nx
                    force.y += fnet * ny
                } else {
                    force.x += random(-1, 1)
                }
            }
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
        let { x, y, vx, vy, mass, force } = this

        if (mouse.draggedBall == this) {
            x = mouse.x
            y = mouse.y
            vx = 0
            vy = 0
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
    constructor(x1, y1, x2, y2,id = randint(0,1e12)) {
        this.x1 = x1;
        this.y1 = y1;
        this.x2 = x2;
        this.y2 = y2;
        this.id = id
        this.vx1 = 0;
        this.vy1 = 0;
        this.vx2 = 0;
        this.vy2 = 0;
    }
    addBoundingBox() {
        let { x1, y1, x2, y2 } = this
        let left = Math.floor(Math.min(x1, x2) / boundingBoxSize)
        let right = Math.floor(Math.max(x1, x2) / boundingBoxSize) + 1
        let down = Math.floor(Math.min(y1, y2) / boundingBoxSize)
        let up = Math.floor(Math.max(y1, y2) / boundingBoxSize) + 1
        for (let i = left; i < right; i++) {
            for (let j = down; j < up; j++) {
                if (!boundingBoxes[j]) boundingBoxes[j] = {}
                if (!boundingBoxes[j][i]) boundingBoxes[j][i] = []
                boundingBoxes[j][i].push(this)
            }
        }
    }
    tick() {
        let { x1, y1, x2, y2, id } = this

        let spinval = ticks/ticksPerFrame/30
        if (id == 'spin') {
            x1 = Math.cos(spinval)*200
            x2 = -Math.cos(spinval)*200
            y1 = 200+Math.sin(spinval)*200
            y2 = 200-Math.sin(spinval)*200
        }
        if (id == 'rspin') {
            x1 = -Math.cos(spinval)*200+400
            x2 = Math.cos(spinval)*200+400
            y1 = 200+Math.sin(spinval)*200
            y2 = 200-Math.sin(spinval)*200
        }

        this.vx1 = (x1 - this.x1)/dt
        this.vy1 = (y1 - this.y1)/dt
        this.vx2 = (x2 - this.x2)/dt
        this.vy2 = (y2 - this.y2)/dt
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
        stroke();
        restore()
    }
}
function surfacePath(...path) {
    for (let i = 0; i < path.length - 1; i += 2) {
        surfaces.push(new Surface(path[i], path[i + 1], path[i + 2], path[i + 3]))
    }
}

let surfaces = []

balls.push(new Ball(0, 120, 1))
balls.push(new Ball(0, 100, 1))
for (let i = 0; i < 300; i++) {
    balls.push(new Ball(random(-200, 200), random(30, 200), 1))
}

surfaces.push(new Surface(0,0,0,0,"spin"))
surfaces.push(new Surface(0,0,0,0,"rspin"))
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
        this.closestBall = null;
        this.draggedBall = null
    }
    tick() {
        let { sx, sy, path, lastx, lasty, draggedBall } = this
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

        let closest = 1e9
        let closestBall = null
        for (let ball of balls) {
            if (dist(x, y, ball.x, ball.y) < Math.min(50 / zoom, closest)) {
                closest = dist(x, y, ball.x, ball.y)
                closestBall = ball
            }
        }
        if (mouse[0] && !draggedBall) {
            this.draggedBall = closestBall
        } else if (!mouse[0] && draggedBall) {
            let prev = screenToWorld(lastx, lasty)
            draggedBall.vx = x - prev.x
            draggedBall.vy = y - prev.y
            this.draggedBall = null
        }

        this.closestBall = closestBall
        this.lastx = sx
        this.lasty = sy
    }
    draw() {
        const { closestBall, path } = this

        save()
        scroll()
        if (closestBall) {
            const { x, y } = closestBall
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
})
