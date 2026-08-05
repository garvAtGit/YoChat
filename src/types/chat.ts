export interface UserData {
  uid: string;
  email?: string;
  username?: string;
  searchName?: string;
  photoURL?: string;
  [key: string]: any;
}

export interface ChatMessage {
  id: string;
  chatId: string;
  senderId: string;
  text: string;
  createdAt: { seconds: number; nanoseconds: number } | Date | null;
  status?: 'sent' | 'delivered' | 'read';
  isOptimistic?: boolean;
}

export interface ChatMeta {
  id: string;
  participants: string[];
  participantDetails: Record<string, { username?: string; email?: string }>;
  updatedAt: { seconds: number; nanoseconds: number } | Date | null;
  lastMessage?: string;
}
