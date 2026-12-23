export interface UserJSON {
  user_id?: string;
  username?: string;
  avatar?: string;
  phone_number?: string;
  created_time?: Date|string;
  last_login_time?: Date|string;

  userId?: string;
  phoneNumber?: string;
  createdTime?: Date|string;
  lastLoginTime?:Date|string;
}
export interface UserPreferences {
  userId: string;
  username: string;
  avatar: string;
}


export interface UserSettings {
  dailyGoal: number;
  reviewGoal: number;
  pronunciation: 'us' | 'uk';
  themeMode: 'light' | 'dark' | 'auto';
  autoPlay: boolean;
}