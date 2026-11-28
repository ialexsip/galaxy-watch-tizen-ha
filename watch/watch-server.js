const http = require('http');
const fs = require('fs');

const base = '/sys/class/power_supply/battery/';

function read(path) {
    try {
        return fs.readFileSync(path, 'utf8').trim();
    } catch (err) {
        return null;
    }
}

function number(path, divisor) {
    const value = read(path);
    if (value === null || !Number.isFinite(Number(value))) {
        return null;
    }
    return Number(value) / divisor;
}

http.createServer(function(req, res) {

    const uptime = read('/proc/uptime');

    const data = {
        model: 'SM-R810',
        battery: number(base + 'capacity', 1),
        status: read(base + 'status'),
        temperature: number(base + 'temp', 10),
        uptime: uptime ? Math.floor(parseFloat(uptime)) : null
    };

    res.writeHead(200, {
        'Content-Type': 'application/json',
        'Cache-Control': 'no-store',
        'Connection': 'close'
    });

    res.end(JSON.stringify(data));

}).listen(8765, '0.0.0.0');
