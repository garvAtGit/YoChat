import { auth, db } from '../firebase.config';
import { 
  signInWithEmailAndPassword, 
  createUserWithEmailAndPassword,
  signOut,
  onAuthStateChanged
} from 'firebase/auth';
import { 
  collection, 
  doc, 
  setDoc, 
  getDoc, 
  getDocs, 
  onSnapshot,
  query,
  orderBy,
  addDoc,
  serverTimestamp,
  where
} from 'firebase/firestore';

/**
 * Authentication service
 */
export const login = async (email, password) => {
  return await signInWithEmailAndPassword(auth, email, password);
};

export const signup = async (email, password, username) => {
  const userCredential = await createUserWithEmailAndPassword(auth, email, password);
  const user = userCredential.user;
  
  // Store user in Firestore
  await setDoc(doc(db, 'users', user.uid), {
    uid: user.uid,
    username: username,
    searchName: username.toLowerCase(),
    email: email,
    createdAt: serverTimestamp()
  });
  
  return user;
};

export const logout = async () => {
  return await signOut(auth);
};

export const subscribeToAuthChanges = (callback) => {
  return onAuthStateChanged(auth, callback);
};

/**
 * User Discovery service
 */
export const subscribeToUsers = (callback) => {
  const usersRef = collection(db, 'users');
  return onSnapshot(usersRef, (snapshot) => {
    const users = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    callback(users);
  });
};

/**
 * Messaging service
 */
// Generate a consistent chat ID based on two user IDs
export const getChatId = (uid1, uid2) => {
  return uid1 < uid2 ? `${uid1}_${uid2}` : `${uid2}_${uid1}`;
};

export const subscribeToMessages = (chatId, callback) => {
  const messagesRef = collection(db, 'chats', chatId, 'messages');
  const q = query(messagesRef, orderBy('createdAt', 'asc'));
  
  return onSnapshot(q, (snapshot) => {
    const messages = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    callback(messages);
  });
};

export const sendMessage = async (chatId, text, senderId) => {
  const messagesRef = collection(db, 'chats', chatId, 'messages');
  return await addDoc(messagesRef, {
    text,
    senderId,
    createdAt: serverTimestamp() // We rely on server timestamp, UI will be optimistic natively
  });
};

// Start or ensure chat document exists (optional structure to list active chats)
export const initializeChat = async (chatId, user1, user2) => {
  const chatRef = doc(db, 'chats', chatId);
  const snap = await getDoc(chatRef);
  if (!snap.exists()) {
    await setDoc(chatRef, {
      participants: [user1.uid, user2.uid],
      participantDetails: {
        [user1.uid]: { username: user1.username || 'Unknown User' },
        [user2.uid]: { username: user2.username || 'Unknown User' }
      },
      updatedAt: serverTimestamp()
    });
  }
};

export const subscribeToActiveChats = (userId, callback) => {
  const chatsRef = collection(db, 'chats');
  const q = query(chatsRef, where('participants', 'array-contains', userId));
  
  return onSnapshot(q, (snapshot) => {
    const chats = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    // Sort client-side by updatedAt if needed
    callback(chats);
  });
};
