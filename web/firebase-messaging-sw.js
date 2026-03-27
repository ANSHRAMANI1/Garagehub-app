importScripts('https://www.gstatic.com/firebasejs/12.11.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/12.11.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyCar4CDrp7xhoDN9vWe9QNMsIISE95OIhE',
  appId: '1:538695932125:web:83ee21d22e02a83d54a334',
  messagingSenderId: '538695932125',
  projectId: 'gm1s54fjdm63qqc1206exhe17cjehb',
  authDomain: 'gm1s54fjdm63qqc1206exhe17cjehb.firebaseapp.com',
  storageBucket: 'gm1s54fjdm63qqc1206exhe17cjehb.firebasestorage.app',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const notification = payload.notification || {};
  const title = notification.title || 'Garage Hub';
  const options = {
    body: notification.body || 'You have a new notification.',
    icon: '/icons/Icon-192.png',
    data: payload.data || {},
  };

  self.registration.showNotification(title, options);
});
