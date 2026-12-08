/**
 * ============================================================================
 * GUJARAT METRO MOBILE APP - AUTOMATED GOOGLE APPS SCRIPT BACKEND (Code.gs)
 * ============================================================================
 *
 * AUTOMATIC SETUP INSTRUCTIONS:
 * 1. Open Google Sheets.
 * 2. Go to Extensions > Apps Script and paste this code.
 * 3. Select function 'setupDatabaseSheets' at the top dropdown and click 'Run' ONCE!
 * 4. All 6 sheets (Users, OTPs, Bookings, Stations, Fares, Timetable) will be auto-created with data!
 * 5. Click Deploy > New deployment > Web App (Execute as: Me, Who has access: Anyone).
 */

function onOpen() {
  setupDatabaseSheets();
}

/**
 * Run this function once manually to build all tabs and populate headers & data instantly
 */
function setupDatabaseSheets() {
  var ss = SpreadsheetApp.getActiveSpreadsheet();

  // 1. Users Sheet
  var usersSheet = ss.getSheetByName("Users") || ss.insertSheet("Users");
  usersSheet.getRange(1, 1, 1, 5).setValues([["Name", "Email", "Mobile", "CreatedAt", "Status"]]);

  // 2. OTPs Sheet
  var otpsSheet = ss.getSheetByName("OTPs") || ss.insertSheet("OTPs");
  otpsSheet.getRange(1, 1, 1, 4).setValues([["Email", "OTP", "Timestamp", "Verified"]]);

  // 3. Bookings Sheet
  var bookingsSheet = ss.getSheetByName("Bookings") || ss.insertSheet("Bookings");
  bookingsSheet.getRange(1, 1, 1, 9).setValues([["TicketID", "UserEmail", "FromStation", "ToStation", "Passengers", "Amount", "JourneyType", "Timestamp", "Status"]]);

  // 4. Stations Sheet
  var stationsSheet = ss.getSheetByName("Stations") || ss.insertSheet("Stations");
  stationsSheet.getRange(1, 1, 1, 6).setValues([["StationID", "StationName", "Line", "Sequence", "DistanceKM", "IsInterchange"]]);
  if (stationsSheet.getLastRow() <= 1) {
    seedStations(stationsSheet);
  }

  // 5. Fares Sheet
  var faresSheet = ss.getSheetByName("Fares") || ss.insertSheet("Fares");
  faresSheet.getRange(1, 1, 1, 4).setValues([["FromStation", "ToStation", "BaseFare", "ReturnFare"]]);
  if (faresSheet.getLastRow() <= 1) {
    seedFares(faresSheet);
  }

  // 6. Timetable Sheet
  var timetableSheet = ss.getSheetByName("Timetable") || ss.insertSheet("Timetable");
  timetableSheet.getRange(1, 1, 1, 6).setValues([["Line", "DayType", "FirstTrain", "LastTrain", "PeakFrequency", "OffPeakFrequency"]]);
  if (timetableSheet.getLastRow() <= 1) {
    seedTimetable(timetableSheet);
  }

  Logger.log("All 6 Google Sheets tabs successfully created and populated!");
  return "Database Setup Complete!";
}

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
      case "get_stations":
        result = getStations();
        break;
      case "get_fares":
        result = getFares(params.fromStation, params.toStation, params.journeyType);
        break;
      case "get_timetable":
        result = getTimetable();
        break;
      case "update_profile":
        result = updateProfile(params);
        break;
      case "delete_account":
        result = deleteAccount(params.email);
        break;
      default:
        result = { status: "success", message: "Gujarat Metro Dynamic API Online" };
    }
  } catch (ex) {
    result = { status: "error", message: ex.toString() };
  }

  return ContentService
    .createTextOutput(JSON.stringify(result))
    .setMimeType(ContentService.MimeType.JSON);
}

function sendOtp(email) {
  if (!email) return { status: "error", message: "Email required" };

  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("OTPs") || ss.insertSheet("OTPs");

  email = email.toString().trim().toLowerCase();
  var otp = Math.floor(1000 + Math.random() * 9000).toString();

  var subject = "Your Gujarat Metro Verification Code";
  var textBody = "Your OTP for Gujarat Metro App is: " + otp + "\nIt is valid for " + OTP_VALID_MINUTES + " minutes. Do not share it with anyone.";
  var htmlBody =
    "<h2 style='color:#F36F21;'>Gujarat Metro Verification Code</h2>" +
    "<p style='font-size:24px;letter-spacing:6px;'><b>" + otp + "</b></p>" +
    "<p>Valid for " + OTP_VALID_MINUTES + " minutes. Do not share this code with anyone.</p>";

  // MailApp needs only the "send email" permission and accepts htmlBody + name,
  // so it is used first; GmailApp is the fallback.
  var sent = false;
  var lastError = "";
  try {
    MailApp.sendEmail({ to: email, subject: subject, body: textBody, htmlBody: htmlBody, name: "Gujarat Metro App" });
    sent = true;
  } catch (err) {
    lastError = err.toString();
    console.error("MailApp failed for " + email + ": " + lastError);
    try {
      GmailApp.sendEmail(email, subject, textBody, { name: "Gujarat Metro App", htmlBody: htmlBody });
      sent = true;
    } catch (err2) {
      lastError = err2.toString();
      console.error("GmailApp failed for " + email + ": " + lastError);
    }
  }

  if (!sent) {
    return { status: "error", message: "Could not send OTP email. " + lastError };
  }

  // Only record the OTP once the email really went out.
  sheet.appendRow([email, otp, new Date().toISOString(), "false"]);

  // The OTP is NOT returned to the app: it must come from the user's inbox.
  return { status: "success", message: "OTP sent to " + email + ". Check Inbox and Spam." };
}

var OTP_VALID_MINUTES = 10;

/**
 * Run this ONCE from the editor (select it, click Run) to grant email permission
 * and check your remaining daily email quota in the Execution log.
 */
function testEmailPermission() {
  var me = Session.getEffectiveUser().getEmail();
  console.log("Remaining daily email quota: " + MailApp.getRemainingDailyQuota());
  MailApp.sendEmail(me, "Gujarat Metro App: email test", "Email sending works.");
  console.log("Test email sent to " + me);
}

function verifyOtp(email, otp, name) {
  if (!email || !otp) return { status: "error", message: "Email and OTP required" };

  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("OTPs");
  if (!sheet) return { status: "error", valid: false };

  var data = sheet.getDataRange().getValues();
  var cleanEmail = email.toString().trim().toLowerCase();
  // Only the most recent OTP for this email counts.
  for (var i = data.length - 1; i >= 1; i--) {
    if (data[i][0].toString().trim().toLowerCase() === cleanEmail) {
      if (data[i][3].toString().toLowerCase() === "true") {
        return { status: "error", valid: false, message: "OTP already used. Request a new one." };
      }
      var sentAt = new Date(data[i][2]);
      if (isNaN(sentAt.getTime()) || (new Date() - sentAt) > OTP_VALID_MINUTES * 60 * 1000) {
        return { status: "error", valid: false, message: "OTP expired. Request a new one." };
      }
      if (data[i][1].toString().trim() === otp.toString().trim()) {
        sheet.getRange(i + 1, 4).setValue("true");
        ensureUserExists(cleanEmail, name || "");
        return { status: "success", valid: true };
      }
      return { status: "error", valid: false, message: "Incorrect OTP" };
    }
  }
  return { status: "error", valid: false, message: "No OTP requested for this email" };
}

function getStations() {
  setupDatabaseSheets();
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Stations");
  var rows = sheet.getDataRange().getValues();
  var stations = [];

  for (var i = 1; i < rows.length; i++) {
    if (rows[i][1]) {
      stations.push({
        id: rows[i][0],
        name: rows[i][1],
        line: rows[i][2],
        sequence: parseInt(rows[i][3]) || 0,
        distanceKm: parseFloat(rows[i][4]) || 0.0,
        isInterchange: rows[i][5] === true || rows[i][5] === "true"
      });
    }
  }

  return { status: "success", stations: stations };
}

function getFares(fromStation, toStation, journeyType) {
  setupDatabaseSheets();
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Fares");

  if (sheet) {
    var rows = sheet.getDataRange().getValues();
    for (var i = 1; i < rows.length; i++) {
      if (rows[i][0] === fromStation && rows[i][1] === toStation) {
        var baseFare = parseFloat(rows[i][2]) || 15.0;
        var returnFare = parseFloat(rows[i][3]) || (baseFare * 1.8);
        var finalFare = (journeyType === "Return Journey") ? returnFare : baseFare;
        return { status: "success", fare: finalFare };
      }
    }
  }

  var fare = calculateDistanceFare(fromStation, toStation, journeyType);
  return { status: "success", fare: fare };
}

function calculateDistanceFare(fromStation, toStation, journeyType) {
  if (fromStation === toStation || !fromStation || !toStation) return 0.0;

  var baseFare = 15.0;
  if (journeyType === "Return Journey") {
    return baseFare * 1.8;
  }
  return baseFare;
}

function getTimetable() {
  setupDatabaseSheets();
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Timetable");
  var rows = sheet.getDataRange().getValues();
  var timetable = [];

  for (var i = 1; i < rows.length; i++) {
    if (rows[i][0]) {
      var firstT = rows[i][2] ? rows[i][2].toString() : "06:20 AM";
      var lastT = rows[i][3] ? rows[i][3].toString() : "10:00 PM";

      if (firstT.indexOf("T") > -1) firstT = "06:20 AM";
      if (lastT.indexOf("T") > -1) lastT = "10:00 PM";

      timetable.push({
        line: rows[i][0],
        dayType: rows[i][1],
        firstTrain: firstT,
        lastTrain: lastT,
        peakFrequency: rows[i][4],
        offPeakFrequency: rows[i][5]
      });
    }
  }

  return { status: "success", timetable: timetable };
}

function bookTicket(data) {
  setupDatabaseSheets();
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Bookings");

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

  return { status: "success", message: "Ticket saved to Google Sheets" };
}

function getTickets(email) {
  // Never return other people's bookings when no email is given.
  if (!email) return { status: "error", message: "Email required", tickets: [] };
  setupDatabaseSheets();
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Bookings");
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

function updateProfile(data) {
  ensureUserExists(data.email, data.name, data.mobile);
  return { status: "success", message: "Profile updated" };
}

function deleteAccount(email) {
  setupDatabaseSheets();
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Users");
  var rows = sheet.getDataRange().getValues();

  for (var i = rows.length - 1; i >= 1; i--) {
    if (rows[i][1].toString().toLowerCase() === email.toString().toLowerCase()) {
      sheet.deleteRow(i + 1);
    }
  }
  return { status: "success", message: "Account deleted" };
}

function ensureUserExists(email, name, mobile) {
  setupDatabaseSheets();
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Users");
  var data = sheet.getDataRange().getValues();

  for (var i = 1; i < data.length; i++) {
    if (data[i][1].toString().toLowerCase() === email.toString().toLowerCase()) {
      if (name) sheet.getRange(i + 1, 1).setValue(name);
      if (mobile) sheet.getRange(i + 1, 3).setValue(mobile);
      return;
    }
  }
  sheet.appendRow([name || email.split('@')[0], email, mobile || "", new Date().toISOString(), "ACTIVE"]);
}

function seedStations(sheet) {
  var stations = [
    ["EW1", "Vastral Gam", "EW", 1, 0.0, false],
    ["EW2", "Nirant Cross Road", "EW", 2, 1.2, false],
    ["EW3", "Vastral", "EW", 3, 2.4, false],
    ["EW4", "Rabari Colony", "EW", 4, 3.8, false],
    ["EW5", "Amraivadi", "EW", 5, 5.0, false],
    ["EW6", "Apparel Park", "EW", 6, 6.3, false],
    ["EW7", "Kankariya East", "EW", 7, 8.1, false],
    ["EW8", "Kalupur Metro Station", "EW", 8, 9.6, false],
    ["EW9", "Gheekanta", "EW", 9, 11.0, false],
    ["EW10", "Old High Court", "EW", 10, 12.5, true],
    ["EW11", "Stadium", "EW", 11, 13.9, false],
    ["EW12", "Commerce Six Road", "EW", 12, 15.2, false],
    ["EW13", "Gujarat University", "EW", 13, 16.5, false],
    ["EW14", "Gurukul Road", "EW", 14, 17.8, false],
    ["EW15", "Doordarshan Kendra", "EW", 15, 19.1, false],
    ["EW16", "Thaltej", "EW", 16, 20.3, false],
    ["EW17", "Thaltej Gam", "EW", 17, 21.1, false],
    ["NS1", "APMC", "NS", 1, 0.0, false],
    ["NS2", "Jivraj Park", "NS", 2, 1.4, false],
    ["NS3", "Rajiv Nagar Metro Station", "NS", 3, 2.8, false],
    ["NS4", "Shreyas", "NS", 4, 4.1, false],
    ["NS5", "Paldi", "NS", 5, 5.5, false],
    ["NS6", "Gandhigram Metro Station", "NS", 6, 7.0, false],
    ["NS7", "Old High Court", "NS", 7, 8.5, true],
    ["NS8", "Usmanpura Metro Station", "NS", 8, 9.8, false],
    ["NS9", "Vijay Nagar Metro Station", "NS", 9, 11.2, false],
    ["NS10", "Vadaj", "NS", 10, 12.6, false],
    ["NS11", "Ranip", "NS", 11, 14.0, false],
    ["NS12", "Sabarmati Metro Station", "NS", 12, 15.5, false],
    ["NS13", "AEC", "NS", 13, 16.9, false],
    ["NS14", "Sabarmati Railway Station", "NS", 14, 18.2, false],
    ["NS15", "Motera Stadium", "NS", 15, 19.8, false]
  ];

  for (var i = 0; i < stations.length; i++) {
    sheet.appendRow(stations[i]);
  }
}

function seedFares(sheet) {
  var fares = [
    ["Vastral Gam", "Nirant Cross Road", 5.0, 9.0],
    ["Vastral Gam", "Vastral", 5.0, 9.0],
    ["Vastral Gam", "Rabari Colony", 10.0, 18.0],
    ["Vastral Gam", "Amraivadi", 10.0, 18.0],
    ["Vastral Gam", "Apparel Park", 15.0, 27.0],
    ["Vastral Gam", "Kalupur Metro Station", 15.0, 27.0],
    ["Vastral Gam", "Old High Court", 20.0, 36.0],
    ["Vastral Gam", "Thaltej Gam", 25.0, 45.0],
    ["APMC", "Jivraj Park", 5.0, 9.0],
    ["APMC", "Paldi", 10.0, 18.0],
    ["APMC", "Old High Court", 15.0, 27.0],
    ["APMC", "Motera Stadium", 20.0, 36.0],
    ["Thaltej Gam", "Old High Court", 15.0, 27.0],
    ["Thaltej Gam", "Kalupur Metro Station", 20.0, 36.0]
  ];

  for (var i = 0; i < fares.length; i++) {
    sheet.appendRow(fares[i]);
  }
}

function seedTimetable(sheet) {
  sheet.getRange("C2:D10").setNumberFormat("@");
  sheet.appendRow(["East-West Line (EW)", "Weekdays (Mon-Fri)", "06:20 AM", "10:00 PM", "Every 10 Mins", "Every 15 Mins"]);
  sheet.appendRow(["East-West Line (EW)", "Saturdays", "06:20 AM", "10:00 PM", "Every 12 Mins", "Every 15 Mins"]);
  sheet.appendRow(["East-West Line (EW)", "Sundays / Holidays", "07:00 AM", "10:00 PM", "Every 15 Mins", "Every 20 Mins"]);
  sheet.appendRow(["North-South Line (NS)", "Weekdays (Mon-Fri)", "06:20 AM", "10:00 PM", "Every 10 Mins", "Every 15 Mins"]);
  sheet.appendRow(["North-South Line (NS)", "Saturdays", "06:20 AM", "10:00 PM", "Every 12 Mins", "Every 15 Mins"]);
  sheet.appendRow(["North-South Line (NS)", "Sundays / Holidays", "07:00 AM", "10:00 PM", "Every 15 Mins", "Every 20 Mins"]);
}
