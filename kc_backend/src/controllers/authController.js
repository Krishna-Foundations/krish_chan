const User = require("../models/User");
const { generateToken } = require("../utils/tokenUtils");
const validator = require("validator");
const { OAuth2Client } = require("google-auth-library");
const client = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

// @route   POST /api/auth/register
// @desc    Register user with email and password
// @access  Public
exports.register = async (req, res) => {
  try {
    const { firstName, lastName, email, phone, password, dateOfBirth } =
      req.body;

    // Validation
    if (!firstName || !lastName || !email || !password) {
      return res.status(400).json({
        success: false,
        message: "Please provide all required fields",
      });
    }

    if (!validator.isEmail(email)) {
      return res.status(400).json({
        success: false,
        message: "Please provide a valid email",
      });
    }

    if (password.length < 6) {
      return res.status(400).json({
        success: false,
        message: "Password must be at least 6 characters",
      });
    }

    // Check if user already exists
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return res.status(400).json({
        success: false,
        message: "User already exists with this email",
      });
    }

    // Parse dateOfBirth - handle DD/MM/YYYY format from Flutter
    let parsedDateOfBirth;
    if (dateOfBirth) {
      const [day, month, year] = dateOfBirth.split('/');
      parsedDateOfBirth = new Date(`${year}-${month}-${day}`);
      
      if (isNaN(parsedDateOfBirth.getTime())) {
        return res.status(400).json({
          success: false,
          message: "Invalid date format. Please use DD/MM/YYYY",
        });
      }
    }

    // Create new user
    const user = new User({
      firstName,
      lastName,
      email,
      phone,
      password,
      dateOfBirth: parsedDateOfBirth,
    });

    await user.save();

    // Generate token
    const token = generateToken(user._id, user.email);

    // Return response
    res.status(201).json({
      success: true,
      message: "User registered successfully",
      token,
      user: {
        id: user._id,
        firstName: user.firstName,
        lastName: user.lastName,
        email: user.email,
        phone: user.phone,
        dateOfBirth: user.dateOfBirth,
        profileImage: user.profileImage,
      },
    });
  } catch (error) {
    console.error("Register error:", error);
    res.status(500).json({
      success: false,
      message: error.message || "Error registering user",
    });
  }
};

// @route   POST /api/auth/login
// @desc    Login user with email and password
// @access  Public
exports.login = async (req, res) => {
  try {
    const { email, password, rememberMe } = req.body;

    // Validation
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: "Please provide email and password",
      });
    }

    // Check if user exists
    const user = await User.findOne({ email }).select("+password");
    if (!user) {
      return res.status(401).json({
        success: false,
        message: "Invalid email or password",
      });
    }

    // Check if password matches
    const isPasswordMatched = await user.matchPassword(password);
    if (!isPasswordMatched) {
      return res.status(401).json({
        success: false,
        message: "Invalid email or password",
      });
    }

    // Update rememberMe preference
    if (rememberMe !== undefined) {
      user.rememberMe = rememberMe;
      await user.save();
    }

    // Generate token
    const token = generateToken(user._id, user.email);

    // Return response
    res.status(200).json({
      success: true,
      message: "Login successful",
      token,
      user: {
        id: user._id,
        firstName: user.firstName,
        lastName: user.lastName,
        email: user.email,
        phone: user.phone,
        dateOfBirth: user.dateOfBirth,
        profileImage: user.profileImage,
      },
    });
  } catch (error) {
    console.error("Login error:", error);
    res.status(500).json({
      success: false,
      message: error.message || "Error logging in",
    });
  }
};

// @route   POST /api/auth/google-login
// @desc    Login/Register user with Google OAuth
// @access  Public
exports.googleLogin = async (req, res) => {
  try {
    const { idToken, firstName, lastName, email, profileImage } = req.body;

    // Validation
    if (!idToken || !email) {
      return res.status(400).json({
        success: false,
        message: "idToken and email are required for Google login",
      });
    }

    // Verify idToken with Google
    const ticket = await client.verifyIdToken({
      idToken: idToken,
      audience: process.env.GOOGLE_CLIENT_ID,
    });
    const payload = ticket.getPayload();
    if (!payload) {
      return res.status(401).json({ success: false, message: "Invalid Google token" });
    }

    const { sub: googleId, email: googleEmail, given_name: firstNameFromGoogle, family_name: lastNameFromGoogle, picture: profileImageFromGoogle } = payload;

    if (googleEmail !== email) {
      return res.status(400).json({ success: false, message: "Email mismatch in Google token" });
    }

    // Check if user exists
    let user = await User.findOne({ email });

    if (user) {
      // Update Google ID if not set
      if (!user.googleId) {
        user.googleId = googleId;
        user.profileImage = profileImageFromGoogle || user.profileImage;
        await user.save();
      }
    } else {
      // Create new user
      user = new User({
        firstName: firstName || firstNameFromGoogle || email.split("@")[0],
        lastName: lastName || lastNameFromGoogle || "",
        email,
        googleId,
        profileImage: profileImageFromGoogle || profileImage || null,
      });
      await user.save();
    }

    // Generate token
    const token = generateToken(user._id, user.email);

    // Return response (remove password if present)
    const userResponse = user.toObject();
    delete userResponse.password;

    res.status(200).json({
      success: true,
      message: "Google login successful",
      token,
      user: userResponse,
    });
  } catch (error) {
    console.error("Google login error:", error);
    res.status(500).json({
      success: false,
      message: error.message || "Error with Google login",
    });
  }
};
// @route   GET /api/auth/me
// @desc    Get current logged in user
// @access  Private
exports.getMe = async (req, res) => {
  try {
    const user = await User.findById(req.user.id);

    res.status(200).json({
      success: true,
      user: {
        id: user._id,
        firstName: user.firstName,
        lastName: user.lastName,
        email: user.email,
        phone: user.phone,
        dateOfBirth: user.dateOfBirth,
        profileImage: user.profileImage,
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Error fetching user profile",
    });
  }
};

// @route   POST /api/auth/logout
// @desc    Logout user
// @access  Private
exports.logout = async (req, res) => {
  res.status(200).json({
    success: true,
    message: "Logged out successfully",
  });
};
