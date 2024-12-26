//import crypto from 'crypto';
//import twilio from 'twilio';
//import sqlite3 from 'sqlite3';
//
//// Twilio configuration
//const accountSid = 'YOUR_TWILIO_ACCOUNT_SID';
//const authToken = 'YOUR_TWILIO_AUTH_TOKEN';
//const twilioPhoneNumber = 'YOUR_TWILIO_PHONE_NUMBER';const client = twilio(accountSid, authToken);
//
//// Database configuration
//const db = new sqlite3.Database('./database.sqlite', sqlite3.OPEN_READWRITE);
//
//// Utility functions
//const generateOTP = (expiresIn = 300000) => ({
//  otp: crypto.randomInt(100000, 999999).toString(),
//  expiresAt: new Date(Date.now() + expiresIn).toISOString(),
//});
//
//const dbQuery = (query, params = []) =>
//  new Promise((resolve, reject) => {
//    db.all(query, params, (err, rows) => (err ? reject(err) : resolve(rows)));
//  });
//
//const dbRun = (query, params = []) =>
//  new Promise((resolve, reject) => {
//    db.run(query, params, function (err) {
//      err ? reject(err) : resolve(this.lastID);
//    });
//  });
//
//// Core functions
//const saveOTP = (phone, otp, expiresAt) =>
//  dbRun('INSERT INTO otp_codes (phone, otpCode, expiresAt) VALUES (?, ?, ?)', [phone, otp, expiresAt]);
//
//const sendOTPSMS = async (phone, otp) => {
//  try {
//    await client.messages.create({
//      body: `Your OTP is: ${otp}`,
//      from: twilioPhoneNumber,
//      to: phone,
//    });
//    console.log(`OTP sent to ${phone}`);
//  } catch (error) {
//    console.error('Error sending OTP via Twilio:', error);
//    throw new Error('Failed to send OTP. Please try again later.');
//  }
//};
//
//const isValidPhoneNumber = async (phone) => {
//  const result = await dbQuery('SELECT userId FROM users WHERE phone = ?', [phone]);
//  return result.length > 0;
//};
//
//const sendOTP = async (phone) => {
//  if (!(await isValidPhoneNumber(phone))) {
//    return { success: false, message: 'Phone number not registered. Please register first.' };
//  }
//
//  const { otp, expiresAt } = generateOTP();
//  await saveOTP(phone, otp, expiresAt);
//  await sendOTPSMS(phone, otp);
//
//  return { success: true, message: 'OTP sent successfully.' };
//};
//
//const verifyOTP = async (phone, providedOTP) => {
//  const result = await dbQuery(
//    `SELECT otpId FROM otp_codes
//     WHERE phone = ? AND otpCode = ? AND expiresAt > CURRENT_TIMESTAMP
//     ORDER BY createdAt DESC LIMIT 1`,
//    [phone, providedOTP]
//  );
//
//  if (result.length === 0) return false;
//
//  const { otpId } = result[0];
//  await dbRun('DELETE FROM otp_codes WHERE otpId = ?', [otpId]);
//  return true;
//};
//
//const getUserByPhone = async (phone) => {
//  const result = await dbQuery('SELECT * FROM users WHERE phone = ?', [phone]);
//  return result.length > 0 ? result[0] : null;
//};
//
//export { sendOTP, verifyOTP, getUserByPhone };
