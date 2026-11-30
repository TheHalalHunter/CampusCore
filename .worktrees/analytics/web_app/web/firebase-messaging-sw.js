// firebase-messaging-sw.js
// Service worker for Firebase Cloud Messaging web push notifications.
// This file must be served at the root of the web app (e.g. /firebase-messaging-sw.js).

importScripts('https://www.gstatic.com/firebasejs/10.12.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.0/firebase-messaging-compat.js');

// Initialize Firebase in the service worker.
// These values match firebase_options.dart — safe to include (not secrets).
firebase.initializeApp({
  apiKey:            "AIzaSyDCse7FB79lRhQFH7EOxlaY9P3UWBN_gdo",
  authDomain:        "campuscore-5658f.firebaseapp.com",
  projectId:         "campuscore-5658f",
  storageBucket:     "campuscore-5658f.firebasestorage.app",
  messagingSenderId: "730507191669",
  appId:             "1:730507191669:web:3c46732f3a8a7008679f3c",
});

const messaging = firebase.messaging();

// Handle background messages — shown as system notifications when the app is not focused.
messaging.onBackgroundMessage(function (payload) {
  const title = payload.notification?.title ?? 'CampusCore';
  const body  = payload.notification?.body  ?? '';

  self.registration.showNotification(title, {
    body,
    icon: '/icons/Icon-192.png',
    badge: '/favicon.png',
    data: payload.data ?? {},
  });
});

// When user taps the notification, focus the app window or open it.
self.addEventListener('notificationclick', function (event) {
  event.notification.close();
  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function (clientList) {
      for (const client of clientList) {
        if ('focus' in client) return client.focus();
      }
      return clients.openWindow('/');
    }),
  );
});
