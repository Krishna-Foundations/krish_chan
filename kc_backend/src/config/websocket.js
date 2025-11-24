const WebSocket = require("ws");
const { handleWS } = require("../controllers/room.controller");
const { rooms, deleteRoom } = require("../models/room");

module.exports = function initWebSocket(server) {
  const wss = new WebSocket.Server({ server });

  wss.on("connection", ws => {
    console.log("🟢 WebSocket client connected");

    ws.on("message", raw => {
      try {
        const data = JSON.parse(raw);
        handleWS(ws, data);
      } catch (e) {
        console.log("❌ Invalid JSON:", raw);
      }
    });

    ws.on("close", () => {
      console.log("🔴 Client disconnected");

      for (let roomCode in rooms) {
        const room = rooms[roomCode];

        if (room.host === ws) {
          console.log("❌ Host left → deleting room", roomCode);
          deleteRoom(roomCode);
          continue;
        }

        for (let peerId in room.peers) {
          if (room.peers[peerId].ws === ws) {
            console.log("❌ Peer left →", peerId);
            delete room.peers[peerId];
          }
        }
      }
    });
  });

  return wss;
};
