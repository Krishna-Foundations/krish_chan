const WebSocket = require("ws");
const signalingController = require("../controllers/room.controller");

module.exports = function (server) {
  const wss = new WebSocket.Server({ server });

  console.log("🟢 WebSocket signaling initialized");

  wss.on("connection", (http) => {
    signalingController.handleConnection(http);
  });
};
