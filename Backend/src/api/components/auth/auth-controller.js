import {
  AuthError,
  registerUser,
  loginUser,
  getUserById,
} from './auth-service.js';

const sendError = (res, error) => {
  if (error instanceof AuthError) {
    return res.status(error.status).json({
      success: false,
      message: error.message,
    });
  }

  return res.status(500).json({
    success: false,
    message: error.message,
  });
};

// Register
const register = async (req, res) => {
  try {
    const result = await registerUser(req.body || {});

    res.status(201).json({
      success: true,
      message: 'Registrasi berhasil',
      ...result,
    });
  } catch (error) {
    sendError(res, error);
  }
};

// Login
const login = async (req, res) => {
  try {
    const result = await loginUser(req.body || {});

    res.status(200).json({
      success: true,
      message: 'Login berhasil',
      ...result,
    });
  } catch (error) {
    sendError(res, error);
  }
};

// Data user yang sedang login
const me = async (req, res) => {
  try {
    const user = await getUserById(req.user.id);

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User tidak ditemukan',
      });
    }

    res.status(200).json({ success: true, user });
  } catch (error) {
    sendError(res, error);
  }
};

export { register, login, me };