// Notificações com o app em segundo plano ou fechado. O SDK mostra a
// notificação que o servidor manda. A versão é a de firebase_core_web e a
// configuração, a de lib/firebase_options.dart: um teste compara as três.

// Antes do SDK: o ouvinte dele encerra o toque sem link e nada abriria.
self.addEventListener('notificationclick', (event) => {
  event.stopImmediatePropagation();
  event.notification.close();
  event.waitUntil((async () => {
    const tabs = await self.clients.matchAll({
      type: 'window',
      includeUncontrolled: true,
    });
    const root = new URL('./', self.location.href).href;
    const tab = tabs.find((client) => client.url.startsWith(root));
    if (tab) {
      tab.postMessage('cnt-open-notices');
      await tab.focus();
      return;
    }
    await self.clients.openWindow(`${root}#/avisos`);
  })());
});

importScripts('https://www.gstatic.com/firebasejs/13.4.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/13.4.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyDCFTIb3wQpU0mlpQaymz6L9-JqkiF95nM',
  appId: '1:652103854523:web:c59a1a0ace3550015dbc9e',
  messagingSenderId: '652103854523',
  projectId: 'manifest-camera-vlhpf',
  authDomain: 'manifest-camera-vlhpf.firebaseapp.com',
  storageBucket: 'manifest-camera-vlhpf.firebasestorage.app',
});
firebase.messaging();
