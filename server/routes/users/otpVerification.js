const express = require("express");
const router = express.Router();
const nodemailer = require("nodemailer");
const pool = require("../../config/connectDB");
require("dotenv").config();
const BASE_URL = process.env.BASE_URL;

// Setup transporter
const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: "tecxzo.dev@gmail.com",
    pass: "vrne xxpg ivgl qunp",
  },
});

// Send OTP
router.post("/sendOTP", async (req, res) => {
  try {
    const { userId, email } = req.body;

    if (!userId || !email) {
      return res.status(400).json({ error: "UserId and Email are required" });
    }

    let otp = Math.floor(100000 + Math.random() * 900000).toString();
    let expiresAt = new Date(Date.now() + 5 * 60 * 1000);

    const [existing] = await pool.execute(
      "SELECT id, otp FROM otps WHERE userId = ? LIMIT 1",
      [userId]
    );

    if (existing.length > 0) {
      await pool.execute(
          "UPDATE otps SET expiresAt = ? WHERE userId = ?",
          [expiresAt, userId]
      );
    otp = existing[0].otp; 
    } else {
      await pool.execute(
          "INSERT INTO otps (userId, otp, expiresAt) VALUES (?, ?, ?)",
          [userId, otp, expiresAt]
      );
    }

    await transporter.sendMail({
      from: '"TecxZo" <tecxzo.dev@gmail.com>',
      to: email,
      subject: "Verify your email - FixHome OTP Code",
      html: `
        <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 600px; margin: auto; border: 1px solid #eaeaea; border-radius: 12px; overflow: hidden; background: #ffffff; box-shadow: 0 4px 12px rgba(0,0,0,0.08);">

        <!-- Header -->
        <div style="background: #0B1320; padding: 24px; text-align: center;">
            <img src="${BASE_URL}" alt="Tecxzo Logo" style="height: 30px;" />
        </div>

        <!-- Body -->
        <div style="padding: 32px; color: #333;">
            <h1 style="margin: 0; color: #0B1320; text-align: center; font-size: 22px;">Verify Your Email</h1>
            
            <p style="font-size: 15px; line-height: 1.6; margin-top: 20px;">
            Hi <b>User</b>, <br/><br/>
            We received a request to verify your email for your <b>FixHome</b> account. 
            Please use the One-Time Password (OTP) below to complete verification:
            </p>

            <!-- OTP Highlight -->
            <div style="text-align: center; margin: 30px 0;">
            <div style="display: inline-block; background: #f4f8ff; border: 2px dashed #0d6efd; border-radius: 12px; padding: 18px 30px;">
                <span style="font-size: 34px; font-weight: bold; letter-spacing: 6px; color: #0d6efd;">
                ${otp}
                </span>
            </div>
            </div>

            <p style="font-size: 14px; line-height: 1.6; color: #444; margin: 0 0 24px;">
            This OTP is valid for the next <b>5 minutes</b>. <br/>
            If you did not request this, please ignore this email.
            </p>

            <!-- Call to Action -->
            <div style="text-align: center;">
            <a href="#" style="display: inline-block; background: #0d6efd; color: #fff; text-decoration: none; font-size: 15px; padding: 14px 28px; border-radius: 8px; font-weight: 600;">
                Verify Email
            </a>
            </div>
        </div>

        <!-- Footer -->
        <div style="background: #f9f9f9; padding: 18px; text-align: center; font-size: 12px; color: #777;">
            © ${new Date().getFullYear()} <b>TecxZo</b>. All rights reserved. <br/>
            FixHome • Powered by Tecxzo <br/><br/>
            Need help? Contact us at 
            <a href="mailto:support@tecxzo.com" style="color:#0d6efd; text-decoration:none;">tecxzo.dev@gmail.com</a>
        </div>
        </div>
      `,
    });

    res.json({ message: "OTP sent successfully"});
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Error sending OTP" });
  }
});

// ✅ Verify OTP
router.post("/verifyOTP", async (req, res) => {
  try {
    const { userId, otp } = req.body;

    if (!userId || !otp) {
      return res.status(400).json({ error: "UserId and OTP are required" });
    }

    const [rows] = await pool.execute(
      "SELECT * FROM otps WHERE userId = ? LIMIT 1",
      [userId]
    );

    if (rows.length === 0) {
      return res.status(400).json({ error: "No OTP found for this user" });
    }

    const record = rows[0];

    if (record.otp.toString().trim() !== otp.toString().trim()) {
        return res.status(400).json({ error: "Invalid OTP" });
    }
    await pool.execute("DELETE FROM otps WHERE id = ?", [record.id]);
    await pool.execute("UPDATE users SET isVerified = ? WHERE id = ?", [true, userId]);


    res.status(200).json({"success" : true });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Server error" });
  }
});

module.exports = router;
