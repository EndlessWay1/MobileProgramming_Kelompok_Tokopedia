import dbExports from "../../../models/index.js";

const {Notifications} = dbExports;


const buildUserFilter = (username) => {
  const clean = username ? String(username).trim().toLowerCase() : '';
  if (clean) {
    return { $or: [{ username: clean }, { username: null }] };
  }
  // jika belum login, hanya tampilkan notifikasi broadcast 
  return { username: null };
};

//ambil daftar notifikasi
const getNotifications = async ({ category, limit = 50, username } = {}) => {
    const filter = buildUserFilter(username);

    if (category) {
        filter.category = category;
    }

    const currentLimit = Math.min(100, Math.max(1, Number(limit) || 50));

    return Notifications.find(filter)
        .sort({ createdAt: -1})
        .limit(currentLimit)
        .lean();
};

//hitung notifikasi yang belum dibaca
const getUnreadCount = async (username) => {
    return Notifications.countDocuments({
        ...buildUserFilter(username),
        isRead: false,
    });
};

//buat notifikasi
const createNotification = async (data) => {
    return Notifications.create(data);
};

//buat tandain 1 notifikasi sudah dibaca
const markNotificationAsRead = async (id) => {
    return Notifications.findByIdAndUpdate(
        id,
        {
            $set: {
                isRead: true,
            },
        },
        {
            new: true,
            runValidators: true,
        },
    );
};

//buat tandain seluruh notifikasi sudah dibaca
const markAllNotificationsAsRead = async (username) => {
    return Notifications.updateMany(
        {
            ...buildUserFilter(username),
            isRead: false,
        },
        {
            $set: {
                isRead: true,
            },
        }
    );
};

export {
    getNotifications,
    getUnreadCount,
    createNotification,
    markNotificationAsRead,
    markAllNotificationsAsRead,
};
