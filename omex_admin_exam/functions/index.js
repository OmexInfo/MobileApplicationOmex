/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

const {onRequest} = require("firebase-functions/v2/https");
const logger = require("firebase-functions/logger");

// Create and deploy your first functions
// https://firebase.google.com/docs/functions/get-started

// exports.helloWorld = onRequest((request, response) => {
//   logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });

const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

exports.sendApprovalNotificationToCandidate = functions.firestore
    .document('registrations/{registrationId}')
    .onUpdate(async (change, context) => {
        const oldData = change.before.data();
        const newData = change.after.data();

        if (newData.status === 'approved' && oldData.status !== 'approved') {
            const candidateUserId = newData.candidateUserId;

            const candidateUserDoc = await admin.firestore().collection('users').doc(candidateUserId).get();
            const userFCMTokensMap = candidateUserDoc.data()?.fcmTokens;

            if (!userFCMTokensMap) {
                console.log(`No FCM tokens found for candidate ${candidateUserId}.`);
                return null;
            }

            const candidateTokens = Object.values(userFCMTokensMap);

            if (candidateTokens.length === 0) {
                console.log(`No valid FCM tokens for candidate ${candidateUserId}.`);
                return null;
            }

            const payload = {
                notification: {
                    title: 'Registration Approved!',
                    body: 'Great news! Your interview registration has been approved by HR.',
                },
                data: {
                    type: 'registration_approved',
                    registrationId: context.params.registrationId,
                },
            };

            return admin.messaging().sendToDevice(candidateTokens, payload);
        }
        return null;
    });
