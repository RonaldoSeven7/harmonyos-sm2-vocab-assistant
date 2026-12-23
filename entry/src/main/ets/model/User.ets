import { relationalStore } from "@kit.ArkData";
import {UserJSON,UserPreferences} from '../interfaces/User'


export class User {
  private userId: string = '';
  private username: string = '';
  private avatar: string = '';
  private phoneNumber: string = '';
  private createdTime: Date = new Date();
  private lastLoginTime: Date = new Date();
  constructor(data: Partial<UserJSON> = {}) {
    if (data) {
      this.userId = data.userId || '';
      this.username = data.username || '';
      this.avatar = data.avatar || '';
      this.phoneNumber = data.phoneNumber || '';
      this.createdTime = data.createdTime ? new Date(data.createdTime) : new Date();
      this.lastLoginTime = data.lastLoginTime ? new Date(data.lastLoginTime) : new Date();
    }
  }
  

  static fromJSON(json: UserJSON): User {
    return new User({
      userId: json.user_id || json.userId || '',
      username: json.username || '',
      avatar: json.avatar || '',
      phoneNumber: json.phone_number || json.phoneNumber || '',
      createdTime: json.created_time ? new Date(json.created_time) : new Date(),
      lastLoginTime: json.last_login_time ? new Date(json.last_login_time) : new Date()
    });
  }
  

  static createDefault(): User {
    const timestamp = Date.now();
    return new User({
      userId: `user_${timestamp}`,
      username: '鸿蒙学习者',
      avatar: 'app.media.ic_avatar',
      phoneNumber: '13800138000',
      createdTime: new Date(),
      lastLoginTime: new Date()
    });
  }
  

  toJSON(): UserJSON {
    return {
      userId: this.userId,
      username: this.username,
      avatar: this.avatar,
      phoneNumber: this.phoneNumber,
      createdTime: this.createdTime.toISOString(),
      lastLoginTime: this.lastLoginTime.toISOString()
    };
  }
  

  toValuesBucket(): relationalStore.ValuesBucket {
    return {
      user_id: this.userId,
      username: this.username,
      avatar: this.avatar,
      phone_number: this.phoneNumber,
      created_time: this.createdTime.toISOString(),
      last_login_time: this.lastLoginTime.toISOString()
    };
  }
  

  toPreferences(): UserPreferences {
    return {
      userId: this.userId,
      username: this.username,
      avatar: this.avatar
    };
  }
  

  updateLoginTime(): void {
    this.lastLoginTime = new Date();
  }
  

  getDaysSinceLastLogin(): number {
    const now = new Date();
    const diffTime = Math.abs(now.getTime() - this.lastLoginTime.getTime());
    return Math.floor(diffTime / (1000 * 60 * 60 * 24));
  }
  

  getRegisterDays(): number {
    const now = new Date();
    const diffTime = Math.abs(now.getTime() - this.createdTime.getTime());
    return Math.floor(diffTime / (1000 * 60 * 60 * 24));
  }
  getUserId(): string {
    return this.userId;
  }

  getUsername(): string {
    return this.username;
  }

  getAvatar(): string {
    return this.avatar;
  }

  getPhoneNumber(): string {
    return this.phoneNumber;
  }

  getCreatedTime(): Date {
    return this.createdTime;
  }

  getLastLoginTime(): Date {
    return this.lastLoginTime;
  }

  setUserId(userId: string): void {
    this.userId = userId;
  }

  setUsername(username: string): void {
    this.username = username;
  }

  setAvatar(avatar: string): void {
    this.avatar = avatar;
  }

  setPhoneNumber(phoneNumber: string): void {
    this.phoneNumber = phoneNumber;
  }

  setCreatedTime(createdTime: Date): void {
    this.createdTime = createdTime;
  }

  setLastLoginTime(lastLoginTime: Date): void {
    this.lastLoginTime = lastLoginTime;
  }


}

export default User;