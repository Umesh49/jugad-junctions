//const express = require('express');
//const { runQuery, getRows } = require('../database');
//const nodemailer = require('nodemailer');
//const router = express.Router();
//
//// Utility function to generate a 6-digit OTP
//const generateOTP = () => Math.floor(100000 + Math.random() * 900000).toString();
//// Create a transporter using Gmail's SMTP and the app password
//const transporter = nodemailer.createTransport({
//  service: 'gmail',  // Using Gmail's SMTP service
//  auth: {
//    user: 'uy24703@gmail.com',  // Your Gmail email address
//    pass: 'uyasitzlsvueubpj',     // Your Gmail app password (replace with your actual app password)
//  },
//});
//
//// Function to send OTP email
//const sendOtpEmail = async (email, otpCode) => {
//  const mailOptions = {
//    from: 'uy24703@gmail.com',
//    to: email,
//    subject: 'Your OTP Code',
//    text: `Your OTP code is: ${otpCode}`,
//  };
//
//  try {
//    await transporter.sendMail(mailOptions);
//    console.info(`OTP email sent to: ${email}`);
//  } catch (error) {
//    console.error(`Failed to send OTP email to ${email}:`, error.message);
//    throw new Error('Failed to send OTP email');
//  }
//};
//
//// Endpoint: POST /check-email
//router.post('/check-email', async (req, res) => {
//  const { email } = req.body;
//
//  if (!email) {
//    return res.status(400).json({ message: 'Email is required' });
//  }
//
//  try {
//    const user = await getRows('SELECT userId FROM users WHERE email = ?', [email]);
//    return res.status(200).json({ exists: user.length > 0 });
//  } catch (error) {
//    console.error('Database error during email check:', error.message);
//    res.status(500).json({ message: 'Internal server error' });
//  }
//});
//
//// Endpoint: POST /send-otp
//router.post('/send-otp', async (req, res) => {
//  const { email } = req.body;
//
//  if (!email) {
//    return res.status(400).json({ message: 'Email is required' });
//  }
//
//  try {
//    const otpCode = generateOTP();
//    const expiresAt = new Date(Date.now() + 5 * 60 * 1000);
//
//    await runQuery('DELETE FROM otp_codes WHERE email = ?', [email]);
//    await runQuery(
//      'INSERT INTO otp_codes (email, otpCode, expiresAt) VALUES (?, ?, ?)',
//      [email, otpCode, expiresAt]
//    );
//
//    await sendOtpEmail(email, otpCode);
//    res.status(200).json({ message: 'OTP sent successfully' });
//  } catch (error) {
//    console.error('Error during OTP generation or email sending:', error.message);
//    res.status(500).json({ message: 'Failed to send OTP' });
//  }
//});
//
//// Endpoint: POST /verify-otp
//router.post('/verify-otp', async (req, res) => {
//  const { email, otp } = req.body;
//
//  if (!email || !otp) {
//    return res.status(400).json({ message: 'Email and OTP are required' });
//  }
//
//  try {
//    const otpRecord = await getRows(
//      'SELECT otpCode, expiresAt FROM otp_codes WHERE email = ? ORDER BY createdAt DESC LIMIT 1',
//      [email]
//    );
//
//    if (otpRecord.length === 0) {
//      return res.status(400).json({ message: 'OTP not found' });
//    }
//
//    const { otpCode, expiresAt } = otpRecord[0];
//
//    if (otp !== otpCode) {
//      console.warn(`Invalid OTP for email: ${email}`);
//      return res.status(400).json({ message: 'Invalid OTP' });
//    }
//
//    if (new Date(expiresAt) < new Date()) {
//      console.warn(`Expired OTP for email: ${email}`);
//      return res.status(400).json({ message: 'OTP has expired' });
//    }
//
//    const user = await getRows('SELECT userId FROM users WHERE email = ?', [email]);
//
//    res.status(200).json({
//      message: 'OTP verified successfully',
//      isNewUser: user.length === 0,
//      userId: user.length > 0 ? user[0].userId : undefined,
//    });
//  } catch (error) {
//    console.error('Error verifying OTP:', error.message);
//    res.status(500).json({ message: 'Failed to verify OTP' });
//  }
//});
//
//module.exports = router;