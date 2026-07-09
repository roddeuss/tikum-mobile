importScripts('https://www.gstatic.com/firebasejs/10.0.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.0.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "AIzaSyAE0Zojz8MgdAsPjAt11bwiqtvJb7nW-Uw",
  authDomain: "tikum-apps.firebaseapp.com",
  projectId: "tikum-apps",
  storageBucket: "tikum-apps.firebasestorage.app",
  messagingSenderId: "637171279075",
  appId: "1:637171279075:web:7a8233a6505495f03551d6"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('Background message:', payload);
  self.registration.showNotification(payload.notification.title, {
    body: payload.notification.body,
  });
});
