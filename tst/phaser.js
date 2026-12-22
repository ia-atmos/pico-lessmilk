#!/usr/bin/env node
// Runs an original game of lessmilk.com (Phaser, in Chromium) with the script
// of keys and mouse of `tst/scripts`, in virtual time, and takes screenshots:
//
//      phaser.js <site dir> <out dir> <frames> <step>
//
// KEYS, MOUSE, MS, and SEED are as in `compare.sh`. The time starts when the
// game leaves its loading screen. Phaser runs at 60 frames per second, since
// some games count frames, and the screenshot `<n>.png` is at `n*MS`.
const { chromium } = require("playwright")
const fs = require("fs"), path = require("path"), http = require("http")
const [site, out, FRAMES, STEP] = process.argv.slice(2)
const MS = +(process.env.MS || 10), SEED = +(process.env.SEED || 1)
const list = s => (s || "").split(",").filter(x => x).map(e => e.split(":"))
const CODE = { "Arrow.Left": 37, "Arrow.Up": 38, "Arrow.Right": 39, "Arrow.Down": 40, Space: 32 }

const script = [
    ...list(process.env.KEYS).map(([f, e, k]) => [f * MS, "key", e, CODE[k] || k.toUpperCase().charCodeAt(0)]),
    ...list(process.env.MOUSE).map(([f, e, x, y]) => [f * MS, "mouse", e, +x, +y]),
].sort((a, b) => a[0] - b[0])

function fake (seed) {
    let now = 1e6, id = 0, cbs = []
    window.requestAnimationFrame = f => (cbs.push(f), ++id)
    window.cancelAnimationFrame = () => {}
    Date.now = () => now
    const D = Date
    window.Date = class extends D { constructor (...a) { a.length ? super(...a) : super(now) } }
    window.Date.now = () => now
    performance.now = () => now
    const M = x => x >>> 0
    let x = M(seed + 0x9E3779B9)
    x = M(x ^ (x >>> 16)); x = M(Math.imul(x, 0x85EBCA6B))
    x = M(x ^ (x >>> 13)); x = M(Math.imul(x, 0xC2B2AE35)); x = M(x ^ (x >>> 16))
    Math.random = () => {
        x = M(x ^ (x << 13)); x = M(x ^ (x >>> 17)); x = M(x ^ (x << 5))
        return x / 4294967296
    }
    window.SOUNDS = []
    window.step = dt => {
        now += dt
        const l = cbs; cbs = []
        l.forEach(f => f(now))
    }
    window.input = (kind, ev, a, b) => {
        const c = document.querySelector("canvas")
        if (kind == "key") {
            const e = new Event(ev == "dn" ? "keydown" : "keyup", { bubbles: true })
            e.keyCode = e.which = a
            window.dispatchEvent(e)
        } else {
            const r = c.getBoundingClientRect()
            const e = new MouseEvent({ dn: "mousedown", up: "mouseup", mv: "mousemove" }[ev],
                { bubbles: true, button: 0, clientX: a + r.left, clientY: b + r.top })
            c.dispatchEvent(e)
        }
    }
}

;(async () => {
    fs.mkdirSync(out, { recursive: true })
    const srv = http.createServer((q, r) => {
        const f = path.join(site, decodeURIComponent(q.url.split("?")[0]).replace(/\/$/, "/index.html"))
        fs.readFile(f, (e, b) => {
            r.writeHead(e ? 404 : 200, { "content-type": /html$/.test(f) ? "text/html" : /js$/.test(f) ? "text/javascript" : /json$/.test(f) ? "application/json" : "application/octet-stream" })
            r.end(b)
        })
    }).listen(0, "127.0.0.1")
    await new Promise(r => srv.on("listening", r))
    const br = await chromium.launch({ args: ["--disable-gpu"] })
    const pg = await br.newPage({ viewport: { width: 700, height: 700 } })
    pg.on("pageerror", e => console.error("error:", e.message))
    await pg.addInitScript(fake, SEED)
    await pg.addInitScript(() => {          // the canvas renderer: the shots do not depend on WebGL
        const get = HTMLCanvasElement.prototype.getContext
        HTMLCanvasElement.prototype.getContext = function (t, ...a) { return /webgl/.test(t) ? null : get.call(this, t, ...a) }
        window.WebGLRenderingContext = undefined
    })
    await pg.goto(`http://127.0.0.1:${srv.address().port}/`)
    // the loading: real time
    let ok = false
    for (let i = 0; i < 400 && !ok; i++) {
        ok = await pg.evaluate(() => {
            step(1000 / 60)
            const g = window.game
            if (!g || !g.state) return false
            const s = g.state.current
            if (!window.PLAY && g.sound && window.Phaser) {
                window.PLAY = Phaser.Sound.prototype.play
                Phaser.Sound.prototype.play = function (...a) { SOUNDS.push([window.T || 0, this.key]); return this }
            }
            return !!s && !/^(Boot|Load|boot|load)$/.test(s) && g.state._created !== false
        })
        await new Promise(r => setTimeout(r, 20))
    }
    if (!ok) console.error("error: it does not load")
    let i = 0, t = 0
    for (let n = +STEP; n <= +FRAMES; n += +STEP) {
        const evs = []
        while (i < script.length && script[i][0] <= n * MS) evs.push(script[i++])
        const [url, w, st] = await pg.evaluate(([t, to, evs]) => {
            const dt = 1000 / 60
            while (t + dt <= to + 1e-6) {
                t += dt; window.T = t
                while (evs.length && evs[0][0] <= t) input(...evs.shift().slice(1))
                step(dt)
            }
            evs.forEach(e => input(...e.slice(1)))
            // the background is of the style of the canvas
            const c = document.querySelector("canvas"), o = document.createElement("canvas")
            o.width = c.width; o.height = c.height
            const g = o.getContext("2d")
            g.fillStyle = c.style.backgroundColor || "#000"
            g.fillRect(0, 0, o.width, o.height)
            g.drawImage(c, 0, 0)
            return [o.toDataURL("image/png"), t, game.state.current]
        }, [t, n * MS, evs])
        t = w
        fs.writeFileSync(`${out}/${n}.png`, Buffer.from(url.split(",")[1], "base64"))
        fs.appendFileSync(`${out}/states.log`, `${n} ${st}\n`)
    }
    fs.writeFileSync(`${out}/sound.log`, (await pg.evaluate(() => SOUNDS)).map(([t, k]) => `${Math.round(t / MS)} ${k}\n`).join(""))
    await br.close(); srv.close()
})()
