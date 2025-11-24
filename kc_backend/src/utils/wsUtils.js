function send(ws, data) {
  if (!ws || ws.readyState !== ws.OPEN) return;
  ws.send(JSON.stringify(data));
}

function broadcast(room, data) {
  if (!room) return;

  send(room.host, data);

  Object.values(room.peers).forEach(peer => {
    send(peer.ws, data);
  });
}

module.exports = {
  send,
  broadcast
};
