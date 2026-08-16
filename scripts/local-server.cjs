const http = require('http')
const fs = require('fs')
const path = require('path')
const { execFile } = require('child_process')

const host = '127.0.0.1'
const port = 4174
const root = path.resolve(__dirname, '..', 'dist')
const pidFile = path.resolve(__dirname, '..', '.local-server.pid')
const url = `http://${host}:${port}`
const shouldOpenBrowser = !process.argv.includes('--no-browser')

const contentTypes = {
  '.css': 'text/css; charset=utf-8',
  '.html': 'text/html; charset=utf-8',
  '.ico': 'image/x-icon',
  '.jpeg': 'image/jpeg',
  '.jpg': 'image/jpeg',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.mp4': 'video/mp4',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.webp': 'image/webp',
}

function openBrowser() {
  execFile('cmd.exe', ['/c', 'start', '', `${url}/`], { windowsHide: true })
}

function resolveRequest(requestUrl) {
  const pathname = decodeURIComponent(new URL(requestUrl, url).pathname)
  const normalized = path.normalize(pathname).replace(/^([/\\])+/, '')
  const requested = path.resolve(root, normalized || 'index.html')

  if (!requested.startsWith(root)) return null
  if (fs.existsSync(requested) && fs.statSync(requested).isFile()) return requested
  return path.join(root, 'index.html')
}

if (!fs.existsSync(path.join(root, 'index.html'))) {
  process.exitCode = 1
  throw new Error('未找到 dist/index.html，请先执行 npm run build。')
}

const server = http.createServer((request, response) => {
  const filePath = resolveRequest(request.url || '/')
  if (!filePath) {
    response.writeHead(403)
    response.end('Forbidden')
    return
  }

  fs.stat(filePath, (statError, stats) => {
    if (statError || !stats.isFile()) {
      response.writeHead(404)
      response.end('Not found')
      return
    }

    const range = request.headers.range
    const type = contentTypes[path.extname(filePath).toLowerCase()] || 'application/octet-stream'

    if (range) {
      const match = /bytes=(\d+)-(\d*)/.exec(range)
      if (!match) {
        response.writeHead(416)
        response.end()
        return
      }
      const start = Number(match[1])
      const end = match[2] ? Number(match[2]) : stats.size - 1
      response.writeHead(206, {
        'Accept-Ranges': 'bytes',
        'Content-Range': `bytes ${start}-${end}/${stats.size}`,
        'Content-Length': end - start + 1,
        'Content-Type': type,
      })
      fs.createReadStream(filePath, { start, end }).pipe(response)
      return
    }

    response.writeHead(200, {
      'Cache-Control': 'no-store, no-cache, must-revalidate, max-age=0',
      'Pragma': 'no-cache',
      'Expires': '0',
      'Content-Length': stats.size,
      'Content-Type': type,
    })
    fs.createReadStream(filePath).pipe(response)
  })
})

server.on('error', (error) => {
  if (error.code === 'EADDRINUSE') {
    if (shouldOpenBrowser) openBrowser()
    process.exit(0)
  }
  throw error
})

server.listen(port, host, () => {
  fs.writeFileSync(pidFile, String(process.pid), 'utf8')
  if (shouldOpenBrowser) openBrowser()
})

function cleanUp() {
  try { fs.unlinkSync(pidFile) } catch {}
  process.exit(0)
}

process.on('SIGINT', cleanUp)
process.on('SIGTERM', cleanUp)
