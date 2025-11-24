const RoomModel = require("../models/room");
const { send, broadcast } = require("../utils/wsUtils");

class SignalingController {
  handleConnection(ws) {
    console.log("🟢 Client connected");

    ws.on("message", (raw) => {
      let data;
      try {
        data = JSON.parse(raw);
      } catch {
        console.log("⚠ Invalid JSON:", raw);
        return;
      }

      this.handleMessage(ws, data);
    });

    ws.on("close", () => this.handleDisconnect(ws));
  }

  handleMessage(ws, data) {
    switch (data.type) {
      case "host_created":
        this.createRoom(ws, data);
        break;

      case "check_room":
        this.checkRoom(ws, data);
        break;

      case "peer_joined":
        this.addPeer(ws, data);
        break;

      case "host_file_info":
        this.saveHostFileInfo(data);
        break;

      case "peer_file_selected":
        this.verifyPeerFile(data);
        break;

      case "start_watch":
      case "chat_message":
      case "sync_play":
      case "sync_pause":
      case "sync_seek":
      case "sync_status":
        this.broadcastToRoom(data);
        break;

      case "request_control":
        this.handleControlRequest(data);
        break;

      case "grant_control":
        this.handleControlGrant(data);
        break;

      case "offer":
      case "answer":
      case "ice_candidate_host":
      case "ice_candidate_peer":
        this.handleWebRTC(data);
        break;
    }
  }

  // ============================
  // ROOM CREATION
  // ============================
  createRoom(ws, { roomCode }) {
    RoomModel.createRoom(roomCode, ws);

    send(ws, { type: "room_ready", roomCode });

    console.log(`🏠 Room created: ${roomCode}`);
  }

  checkRoom(ws, { roomCode }) {
    const room = RoomModel.getRoom(roomCode);
    send(ws, room ? { type: "room_valid" } : { type: "room_invalid" });
  }

  // ============================
  // PEER JOIN
  // ============================
  addPeer(ws, { roomCode, peerId, name }) {
    const room = RoomModel.getRoom(roomCode);
    if (!room) return send(ws, { type: "error", message: "Room not found" });

    room.peers[peerId] = {
      ws,
      name,
      matched: false
    };

    console.log(`👤 Peer joined: ${peerId}`);

    const peerList = Object.entries(room.peers).map(([id, p]) => ({
      peerId: id,
      name: p.name
    }));

    broadcast(room, { type: "peer_list_update", peers: peerList });

    if (room.hostFile) {
      send(ws, { type: "host_file_info", ...room.hostFile });
    }
  }

  // ============================
  // HOST FILE
  // ============================
  saveHostFileInfo(data) {
    const room = RoomModel.getRoom(data.roomCode);
    if (!room) return;

    room.hostFile = data;

    broadcast(room, { type: "host_file_info", ...data });
  }

  // ============================
  // FILE MATCH CHECK
  // ============================
  verifyPeerFile(data) {
    const room = RoomModel.getRoom(data.roomCode);
    if (!room || !room.hostFile) return;

    const host = room.hostFile;

    const matched =
      data.fileHash === host.fileHash &&
      data.duration === host.duration &&
      data.fileSize === host.fileSize;

    room.peers[data.peerId].matched = matched;

    send(room.host, {
      type: "peer_file_match_status",
      peerId: data.peerId,
      matched
    });

    const allMatched = Object.values(room.peers).every(p => p.matched);

    if (allMatched) {
      send(room.host, { type: "all_matched" });
    }
  }

  // ============================
  // BROADCAST EVENTS
  // ============================
  broadcastToRoom(data) {
    const room = RoomModel.getRoom(data.roomCode);
    if (!room) return;
    broadcast(room, data);
  }

  // ============================
  // CONTROL SYSTEM
  // ============================
  handleControlRequest({ roomCode, peerId, peerName }) {
    const room = RoomModel.getRoom(roomCode);
    if (!room) return;

    send(room.host, {
      type: "control_request",
      peerId,
      peerName
    });
  }

  handleControlGrant({ roomCode, peerId }) {
    const room = RoomModel.getRoom(roomCode);
    if (!room) return;

    const peer = room.peers[peerId];
    if (!peer) return;

    send(peer.ws, { type: "control_granted" });

    broadcast(room, {
      type: "controller_update",
      peerId
    });
  }

  // ============================
  // WEBRTC SIGNALS
  // ============================
  handleWebRTC(data) {
    const room = RoomModel.getRoom(data.roomCode);
    if (!room) return;

    if (data.type === "offer" || data.type === "ice_candidate_host") {
      const peer = room.peers[data.peerId];
      if (peer) send(peer.ws, data);
    }

    if (data.type === "answer" || data.type === "ice_candidate_peer") {
      send(room.host, data);
    }
  }

  // ============================
  // DISCONNECT
  // ============================
  handleDisconnect(ws) {
    const rooms = RoomModel.listRooms();

    for (let code in rooms) {
      const room = rooms[code];

      if (room.host === ws) {
        console.log(`❌ Host left → Remove room ${code}`);
        RoomModel.deleteRoom(code);
        continue;
      }

      for (let peerId in room.peers) {
        if (room.peers[peerId].ws === ws) {
          console.log(`❌ Peer left: ${peerId}`);
          delete room.peers[peerId];
        }
      }
    }
  }
}

module.exports = new SignalingController();
