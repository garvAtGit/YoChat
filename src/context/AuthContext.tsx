"use client";

import React, { createContext, useContext, useEffect, useState } from 'react';
import { subscribeToAuthChanges, subscribeToUsers } from '../services/dataService';

export interface UserData {
  uid: string;
  email?: string;
  username?: string;
  searchName?: string;
  [key: string]: any;
}

interface AuthContextType {
  user: any;
  loading: boolean;
  allUsers: UserData[];
}

const AuthContext = createContext<AuthContextType>({
  user: null,
  loading: true,
  allUsers: []
});

export const useAuth = () => useContext(AuthContext);

export const AuthProvider = ({ children }: { children: React.ReactNode }) => {
  const [user, setUser] = useState<any>(null);
  const [loading, setLoading] = useState(true);
  const [allUsers, setAllUsers] = useState<UserData[]>([]);

  useEffect(() => {
    const unsubscribeAuth = subscribeToAuthChanges((firebaseUser: any) => {
      setUser(firebaseUser);
      setLoading(false);
    });

    const unsubscribeUsers = subscribeToUsers((usersList: any) => {
      setAllUsers(usersList);
    });

    return () => {
      unsubscribeAuth();
      unsubscribeUsers();
    };
  }, []);

  return (
    <AuthContext.Provider value={{ user, loading, allUsers }}>
      {children}
    </AuthContext.Provider>
  );
};
