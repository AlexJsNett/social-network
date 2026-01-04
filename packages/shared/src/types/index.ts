export interface User {
  id: string;
  username: string;
  avatarUrl?: string;
  // Внутренние поля, которые не приходят из API
  isOnline?: boolean;
  lastSeen?: Date;
}

export type WsEvent =
  | { type: "USER_ONLINE"; userId: string }
  | { type: "NEW_POST"; postId: string };
