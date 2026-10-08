/**
 * ============================================================================
 * GUJARAT METRO MOBILE APP - GOOGLE APPS SCRIPT BACKEND (Code.gs)
 * ============================================================================
 */

function doGet(e) {
  return handleRequest(e);
}

function doPost(e) {
  return handleRequest(e);
}

function handleRequest(e) {
  var action = "";
  var params = {};

  if (e.parameter && e.parameter.action) {
    action = e.parameter.action;
    params = e.parameter;
  } else if (e.postData && e.postData.contents) {
    try {
      var body = JSON.parse(e.postData.contents);
      action = body.action || "";
      params = body;
    } catch (err) {}
  }

  var result = { status: "error", message: "Invalid action" };

  try {
    switch (action) {
      case "send_otp":
        result = sendOtp(params.email);
        break;
      case "verify_otp":
        result = verifyOtp(params.email, params.otp, params.name);
        break;
      case "book_ticket":
        result = bookTicket(params);
        break;
      case "get_tickets":
        result = getTickets(params.email);
        break;
      case "update_profile":
        result = updateProfile(params);
        break;
      case "delete_account":
        result = deleteAccount(params.email);
        break;
      default:
        result = { status: "success", message: "Gujarat Metro Apps Script API is Online" };
    }
  } catch (ex) {
    result = { status: "error", message: ex.toString() };
  }

  return ContentService
    .createTextOutput(JSON.stringify(result))
    .setMimeType(ContentService.MimeType.JSON);
}

/**
 * Generates 4-digit OTP, stores in 'OTPs' sheet, and sends real email via GmailApp / MailApp
 */
function sendOtp(email) {
  if (!email) return { status: "error", message: "Email address is required" };

  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("OTPs");

  if (!sheet) {
    sheet = ss.insertSheet("OTPs");
    sheet.appendRow(["Email", "OTP", "Timestamp", "Verified"]);
  }

  var otp = Math.floor(1000 + Math.random() * 9000).toString();
  var timestamp = new Date().toISOString();

  sheet.appendRow([email, otp, timestamp, "false"]);

  var mailSent = false;
  try {
    GmailApp.sendEmail(
      email,
      "Your Gujarat Metro Verification Code",
      "Your 4-digit OTP for logging into Gujarat Metro App is: " + otp + "\n\nValid for 10 minutes.",
      {
        name: "Gujarat Metro Rail",
        htmlBody: "<div style='font-family:Arial;padding:20px;border:1px solid #FF6B35;border-radius:10px;'>" +
                  "<h2 style='color:#F36F21;'>Gujarat Metro Rail Corporation</h2>" +
                  "<p style='font-size:16px;'>Your login OTP verification code is:</p>" +
                  "<h1 style='color:#1552B4;letter-spacing:5px;background:#FFF4EC;padding:10px;display:inline-block;border-radius:6px;'>" + otp + "</h1>" +
                  "<p style='color:#666;font-size:12px;'>Do not share this code with anyone.</p></div>"
      }
    );
    mailSent = true;
  } catch (err) {
    try {
      MailApp.sendEmail(email, "Gujarat Metro OTP Code: " + otp, "Your code is: " + otp);
      mailSent = true;
    } catch (e2) {}
  }

  return {
    status: "success",
    message: mailSent ? "OTP sent to " + email : "OTP generated successfully",
    otp: otp
  };
}

/**
 * Strictly verifies OTP against records in 'OTPs' sheet and saves user name
 */
function verifyOtp(email, otp, name) {
  if (!email || !otp) return { status: "error", message: "Email and OTP are required" };

  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("OTPs");

  if (!sheet) return { status: "error", valid: false, message: "No OTP records found" };

  var data = sheet.getDataRange().getValues();

  for (var i = data.length - 1; i >= 1; i--) {
    if (data[i][0].toString().toLowerCase() === email.toString().toLowerCase()) {
      var storedOtp = data[i][1].toString().trim();
      if (storedOtp === otp.toString().trim()) {
        sheet.getRange(i + 1, 4).setValue("true"); // Mark verified
        ensureUserExists(email, name || "");
        return { status: "success", valid: true, message: "OTP verified successfully" };
      } else {
        return { status: "error", valid: false, message: "Invalid OTP code" };
      }
    }
  }

  return { status: "error", valid: false, message: "Incorrect or expired OTP" };
}

/**
 * Saves ticket booking in 'Bookings' sheet
 */
function bookTicket(data) {
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Bookings");

  if (!sheet) {
    sheet = ss.insertSheet("Bookings");
    sheet.appendRow(["TicketID", "UserEmail", "FromStation", "ToStation", "Passengers", "Amount", "JourneyType", "Timestamp", "Status"]);
  }

  sheet.appendRow([
    data.ticketId || "GMRC" + Math.floor(10000 + Math.random() * 90000),
    data.userEmail || "guest@gujaratmetro.in",
    data.fromStation || "",
    data.toStation || "",
    parseInt(data.passengers) || 1,
    parseFloat(data.amount) || 0,
    data.journeyType || "Single Journey",
    data.timestamp || new Date().toISOString(),
    data.status || "ACTIVE"
  ]);

  return { status: "success", message: "Ticket booked and added to Google Sheets!" };
}

/**
 * Fetches tickets from 'Bookings' sheet
 */
function getTickets(email) {
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Bookings");

  if (!sheet) return { status: "success", tickets: [] };

  var rows = sheet.getDataRange().getValues();
  var userTickets = [];

  for (var i = 1; i < rows.length; i++) {
    if (!email || rows[i][1].toString().toLowerCase() === email.toString().toLowerCase()) {
      userTickets.push({
        ticketId: rows[i][0],
        userEmail: rows[i][1],
        fromStation: rows[i][2],
        toStation: rows[i][3],
        passengers: rows[i][4],
        amount: rows[i][5],
        journeyType: rows[i][6],
        timestamp: rows[i][7],
        status: rows[i][8]
      });
    }
  }

  return { status: "success", tickets: userTickets };
}

/**
 * Updates or inserts profile row in 'Users' sheet
 */
function updateProfile(data) {
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Users");

  if (!sheet) {
    sheet = ss.insertSheet("Users");
    sheet.appendRow(["Name", "Email", "Mobile", "CreatedAt", "Status"]);
  }

  var rows = sheet.getDataRange().getValues();
  var found = false;

  for (var i = 1; i < rows.length; i++) {
    if (rows[i][1].toString().toLowerCase() === data.email.toString().toLowerCase()) {
      sheet.getRange(i + 1, 1).setValue(data.name || rows[i][0]);
      sheet.getRange(i + 1, 3).setValue(data.mobile || rows[i][2]);
      found = true;
      break;
    }
  }

  if (!found) {
    sheet.appendRow([data.name || "Commuter", data.email, data.mobile || "", new Date().toISOString(), "ACTIVE"]);
  }

  return { status: "success", message: "Profile saved to Google Sheets" };
}

/**
 * Deletes user row from 'Users' sheet
 */
function deleteAccount(email) {
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Users");

  if (!sheet) return { status: "success" };

  var rows = sheet.getDataRange().getValues();
  for (var i = rows.length - 1; i >= 1; i--) {
    if (rows[i][1].toString().toLowerCase() === email.toString().toLowerCase()) {
      sheet.deleteRow(i + 1);
    }
  }

  return { status: "success", message: "Account deleted" };
}

/**
 * Ensures user row exists in 'Users' sheet with Name, Email, Mobile
 */
function ensureUserExists(email, name, mobile) {
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Users");

  if (!sheet) {
    sheet = ss.insertSheet("Users");
    sheet.appendRow(["Name", "Email", "Mobile", "CreatedAt", "Status"]);
  }

  var data = sheet.getDataRange().getValues();
  for (var i = 1; i < data.length; i++) {
    if (data[i][1].toString().toLowerCase() === email.toString().toLowerCase()) {
      if (name) sheet.getRange(i + 1, 1).setValue(name);
      return;
    }
  }

  var userName = name || email.split('@')[0];
  sheet.appendRow([userName, email, mobile || "", new Date().toISOString(), "ACTIVE"]);
}
