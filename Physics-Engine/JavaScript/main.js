let canvas = document.getElementById('canvas')
let ctx = canvas.getContext('2d')
let gravity = { x: 0, y: -0.25 }
let wind = {vx:0,vy:0,drag:0.001}
window = {window,...Math}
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
        ctx.transform(zoom, 0, 0, -zoom, -scrollx * zoom + canvas.width * zoom / 2, scrolly * zoom + canvas.height * zoom / 2);
    } else {
        ctx.setTransform(zoom, 0, 0, -zoom, -scrollx * zoom + canvas.width * zoom / 2, scrolly * zoom + canvas.height * zoom / 2);
    }
}
function untransform(x, y) { // world -> screen
    return { x: x * zoom - scrollx * zoom + canvas.width * zoom / 2, y: -y * zoom + scrolly * zoom + canvas.height * zoom / 2 }
}
function transform(x, y) { // screen -> world
    return { x: (x + scrollx * zoom - canvas.width * zoom / 2) / zoom, y: -(y - scrolly * zoom - canvas.height * zoom / 2) / zoom };
}
function dist(a, b, c = 0, d = 0) {
    return ((a - c) ** 2 + (b - d) ** 2) ** 0.5
}
function random(...args) {
    if (args.length == 1) {
        return Math.random()*args[0]
    }
    if (args.length == 2) {
        return Math.random()*(args[1]-args[0])+args[0]
    }
}
function randint(...args){
    return Math.floor(random(...args))
}
let fpsLimit = 60
let lastFrame = time
let ticksPerFrame = 30;
let dt = 1 / ticksPerFrame
function animationFrame() {
    with (ctx) {
        resetTransform();
        fillStyle = '#999'
        fillRect(0, 0, canvas.width, canvas.height);
    }
    if (mouse[1] || mouse[0]&&!mouse.closestBall&&!mouse.draggedBall) {
        scrollx -= (mouse.sx - mouse.lastx) / zoom
        scrolly += (mouse.sy - mouse.lasty) / zoom
    }
    mouse.tick()
    for (let i = 0; i < ticksPerFrame; i++) {
        balls.forEach(t => t.calculateForces())
        balls.forEach(t => t.move())
        surfaces.forEach(t => t.tick())
    }
    balls.forEach(t => t.draw())
    surfaces.forEach(t => t.draw())
    mouse.draw()
    setTimeout(_ => requestAnimationFrame(animationFrame), 1000 / fpsLimit - (time - lastFrame))
    lastFrame = time
}
requestAnimationFrame(animationFrame)
let boundingBoxes = {}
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
    }
    calculateForces() {
        const { x, y, vx, vy, size, mass } = this
        let force = { x: 0, y: 0 }
        force.x += gravity.x * mass
        force.y += gravity.y * mass
        for (let surface of surfaces) { // surface collision
            const { x1, y1, x2, y2, vx: surfaceVx, vy: surfaceVy } = surface

            // find point on surface closest to ball
            let t = ((x - x1) * (x2 - x1) + (y - y1) * (y2 - y1)) / dist(x1, y1, x2, y2) ** 2
            if (t < 0) t = 0;
            if (t > 1) t = 1;
            let sx = x1 + t * (x2 - x1)
            let sy = y1 + t * (y2 - y1)
            let dx = x - sx
            let dy = y - sy
            let distance = dist(x, y, sx, sy)
            let inside = size - distance
            if (distance > 0) {
                if (inside > 0) {
                    let nx = dx / distance
                    let ny = dy / distance
                    let rvx = vx - surfaceVx
                    let rvy = vy - surfaceVy
                    let rv = rvx * nx + rvy * ny
                    let k = mass * 100; // wall stiffness
                    let fnet = inside * k - 0.5 * (mass * k) ** 0.5 * rv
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

                }
            } else {
                force.x += random(-1,1)
            }
        }
        for (let b of balls) { // ball collisions
            if (b == this) continue
            let dx = x-b.x
            let dy = y-b.y
            let distance = dist(x,y,b.x,b.y)
            let inside = size + b.size - distance
            if (distance > 0) {
                if (inside > 0) {
                    let nx = dx / distance
                    let ny = dy / distance
                    let rvx = vx - b.vx
                    let rvy = vy - b.vy
                    let rv = rvx * nx + rvy * ny
                    let k = 3; // ball stiffness
                    let fnet = inside * k - 1 * (mass * k) ** 0.5 * rv
                    force.x += fnet * nx
                    force.y += fnet * ny
                }
            } else {
                force.x += random(-1,1)
            }
        }
        //air resistance
        let rvx = vx - wind.vx
        let rvy = vy - wind.vy
        let rvmag = dist(rvx,rvy)
        force.x -= wind.drag*rvmag*rvx
        force.y -= wind.drag*rvmag*rvy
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

        ctx.save()
        scroll()
        ctx.beginPath()
        ctx.arc(x, y, size, 0, 2 * pi);
        ctx.fillStyle = "#000"
        ctx.fill();
        ctx.restore()
    }
}
class Surface {
    constructor(x1, y1, x2, y2) {
        this.x1 = x1;
        this.y1 = y1;
        this.x2 = x2;
        this.y2 = y2;
        this.vx = 0;
        this.vy = 0;
    }
    tick() {
        let { x1, y1,x2,y2, vx, vy} = this
        x1 += vx * dt
        y1 += vy * dt
        x2 += vx * dt
        y2 += vy * dt
        this.x1 = x1
        this.y1 = y1
        this.x2 = x2
        this.y2 = y2
        this.vx = vx
        this.vy = vy
    }
    draw() {
        const { x1, y1, x2, y2 } = this

        scroll()
        ctx.beginPath();
        ctx.moveTo(x1, y1);
        ctx.lineTo(x2, y2);
        ctx.lineWidth = 2
        ctx.stroke();
    }
}
function surfacePath(...path) {
    for (let i = 0;i<path.length-1;i+=2) {
        surfaces.push(new Surface(path[i], path[i+1], path[i+2], path[i+3]))
    }
}

balls.push(new Ball(0, 120, 1))
balls.push(new Ball(0, 100, 1))
for (let i = 0;i<300;i++) {
    balls.push(new Ball(random(-200,200), random(-30,30), 1))
}

let surfaces = []

surfacePath(-500,300,-500,0,500,0,1000,200)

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
        let { sx, sy, path, lastx, lasty , draggedBall} = this
        this.x = transform(sx, sy).x
        this.y = transform(sx, sy).y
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
        } else if (!mouse[0]&&draggedBall) {
            let prev = transform(lastx,lasty)
            draggedBall.vx = x-prev.x
            draggedBall.vy = y-prev.y
            this.draggedBall = null
        }

        this.closestBall = closestBall
        this.lastx = sx
        this.lasty = sy
    }
    draw() {
        const { closestBall, path } = this

        ctx.save()
        scroll()
        if (closestBall) {
            const { x, y } = closestBall
            let angle = time / 1000
            ctx.translate(x, y)
            ctx.rotate(angle)
            ctx.beginPath()
            let orbitRadius = 20
            let base = 25
            let height = 30
            for (let i = 0; i < 4; i++) {
                ctx.rotate(pi / 2)
                ctx.moveTo(orbitRadius, 0)
                ctx.lineTo(orbitRadius + height, base / 2)
                ctx.lineTo(orbitRadius + height, -base / 2)
                ctx.lineTo(orbitRadius, 0)
            }
            ctx.fillStyle = '#000'
            ctx.fill()
            ctx.strokeStyle = '#fff'
            ctx.lineWidth = 2;
            ctx.stroke()
        } else {
            let w = 5
            ctx.lineWidth = w
            ctx.lineCap = 'round'
            ctx.strokeStyle = '#fff'
            for (let i = 1; i < path.length; i++) {
                w += 15 / (path.length - 1)
                ctx.lineWidth = w
                ctx.beginPath()
                ctx.moveTo(path[i - 1][0], path[i - 1][1])
                ctx.lineTo(path[i][0], path[i][1])
                ctx.stroke()
            }
            w = 3
            ctx.lineWidth = w
            ctx.lineCap = 'round'
            ctx.strokeStyle = '#000'
            for (let i = 1; i < path.length; i++) {
                w += 15 / (path.length - 1)
                ctx.lineWidth = w
                ctx.beginPath()
                ctx.moveTo(path[i - 1][0], path[i - 1][1])
                ctx.lineTo(path[i][0], path[i][1])
                ctx.stroke()
            }
        }
        ctx.restore()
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
addEventListener('beforeunload', e=>{
    localStorage.zoom = zoom
    localStorage.scrollx = scrollx
    localStorage.scrolly = scrolly
})
document.addEventListener('wheel', e => {
    let o = transform(mouse.sx, mouse.sy)
    if (e.deltaY > 0) {
        zoom /= 1.2
    }
    if (e.deltaY < 0) {
        zoom *= 1.2
    }
    if (zoom > 10) zoom = 10;
    if (zoom < 1 / 10) zoom = 1 / 10
    let n = transform(mouse.sx, mouse.sy)
    scrollx -= n.x - o.x
    scrolly -= n.y - o.y
})
