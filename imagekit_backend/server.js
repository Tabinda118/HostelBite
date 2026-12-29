const express = require('express');

// dotenv package import karta hai.
// config() .env file ko read karta hai.
require('dotenv').config();

// ImageKit ka Node.js SDK import karta hai.
const ImageKit = require('@imagekit/nodejs');


//new code1 these are imports
const { initializeApp, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore } = require('firebase-admin/firestore');

const serviceAccount = require('./serviceAccountKey.json');

//is ka kam: Backend ko Firebase Admin credentials dena, taake woh Firebase Authentication verify kar sake.
initializeApp({
    credential: cert(serviceAccount),
});

const auth = getAuth();
const db = getFirestore();

// Express application create karta hai.
const app = express();

// Backend ka port number.
const PORT = 3000;

// ImageKit ka instance create karta hai.
const imagekit = new ImageKit({
    privateKey: process.env.IMAGEKIT_PRIVATE_KEY,
});

// JSON request data read karne ke liye middleware.
app.use(express.json());

//new code 2
// Firebase user ko verify karta hai.
//is ka kam: Flutter se aane wala Firebase token check karna. Valid token hua toh user ki information req.user mein available hogi.
async function verifyFirebaseToken(req, res, next) {
    try {
        const authHeader = req.headers.authorization;

        if (!authHeader || !authHeader.startsWith('Bearer ')) {
            return res.status(401).json({
                message: 'Authorization token missing',
            });
        }

        const idToken = authHeader.split('Bearer ')[1];

        const decodedToken = await auth.verifyIdToken(idToken);

        req.user = decodedToken;

        next();
    } catch (error) {
        return res.status(401).json({
            message: 'Invalid or expired Firebase token',
        });
    }
}

//new code 3
async function verifyChefRole(req, res, next) {
    try {
        const userDoc = await db
            .collection('users')
            .doc(req.user.uid)
            .get();

        if (!userDoc.exists || userDoc.data().role !== 'chef') {
            return res.status(403).json({
                message: 'Only chefs can upload meal images',
            });
        }

        next();
    } catch (error) {
        return res.status(500).json({
            message: 'Unable to verify user role',
        });
    }
}

// GET route
app.get('/', (req, res) => {
    res.send('HostelBite ImageKit Backend is Running!');
});


// ImageKit upload authentication route
app.get(
    '/imagekit-auth',
    verifyFirebaseToken,
    verifyChefRole,
    (req, res) => {
        const authenticationParameters =
            imagekit.helper.getAuthenticationParameters();

        res.json({
            ...authenticationParameters,
            publicKey: process.env.IMAGEKIT_PUBLIC_KEY,
        });
    }
);

// Server start karta hai.
app.listen(PORT, () => {
    console.log(`Server is running on port ${PORT}`);
});