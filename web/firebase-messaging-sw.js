// Import and configure the Firebase SDK
importScripts('https://www.gstatic.com/firebasejs/10.4.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.4.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyBqhkr7vGm5cPHq9tP7f3EXAMPLEKEY',
  authDomain: 'festi-4bcc8.firebaseapp.com',
  projectId: 'festi-4bcc8',
  storageBucket: 'festi-4bcc8.appspot.com',
  messagingSenderId: '12345678',
  appId: '1:12345678:web:abcdef123456'
});

const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage(function(payload) {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  
  const notificationTitle = payload.notification?.title || 'Festival Announcement';
  const notificationOptions = {
    body: payload.notification?.body || 'You have a new announcement',
    icon: '/favicon.ico',
    badge: '/favicon.ico'
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
