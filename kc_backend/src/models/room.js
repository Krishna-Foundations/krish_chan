let rooms = {};

const RoomModel = {
  createRoom(roomCode, hostWs) {
    rooms[roomCode] = {
      host: hostWs,
      hostFile: null,
      peers: {}
    };
  },

  getRoom(roomCode) {
    return rooms[roomCode];
  },

  deleteRoom(roomCode) {
    delete rooms[roomCode];
  },

  listRooms() {
    return rooms;
  }
};

module.exports = RoomModel;
