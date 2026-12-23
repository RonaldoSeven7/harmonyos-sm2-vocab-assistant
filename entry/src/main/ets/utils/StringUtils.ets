

export class StringUtils {

  

  static isEmpty(str: string | null | undefined): boolean {
    return !str || str.trim().length === 0;
  }

  

  static isNotEmpty(str: string | null | undefined): boolean {
    return !StringUtils.isEmpty(str);
  }

  

  static truncate(str: string, maxLength: number, ellipsis: string = '...'): string {
    if (!str || str.length <= maxLength) {
      return str || '';
    }

    if (maxLength <= ellipsis.length) {
      return ellipsis.substring(0, maxLength);
    }

    return str.substring(0, maxLength - ellipsis.length) + ellipsis;
  }

  

  static trim(str: string): string {
    return str ? str.trim() : '';
  }

  

  static toLowerCase(str: string): string {
    return str ? str.toLowerCase() : '';
  }

  

  static toUpperCase(str: string): string {
    return str ? str.toUpperCase() : '';
  }

  

  static capitalize(str: string): string {
    if (StringUtils.isEmpty(str)) {
      return '';
    }
    return str.charAt(0).toUpperCase() + str.slice(1).toLowerCase();
  }

  

  static toCamelCase(str: string): string {
    if (StringUtils.isEmpty(str)) {
      return '';
    }

    return str
      .toLowerCase()
      .replace(/[^a-zA-Z0-9]+(.)/g, (_, chr:string) => chr.toUpperCase());
  }

  

  static contains(str: string, substring: string): boolean {
    return str && substring ? str.includes(substring) : false;
  }

  

  static startsWith(str: string, prefix: string): boolean {
    return str && prefix ? str.startsWith(prefix) : false;
  }

  

  static endsWith(str: string, suffix: string): boolean {
    return str && suffix ? str.endsWith(suffix) : false;
  }

  

  static replaceAll(str: string, search: string, replacement: string): string {
    if (!str || !search) {
      return str || '';
    }
    return str.split(search).join(replacement);
  }

  

  static removeWhitespace(str: string): string {
    if (!str) {
      return '';
    }
    return str.replace(/\s+/g, '');
  }

  

  static extractNumbers(str: string): string {
    if (!str) {
      return '';
    }
    return str.replace(/\D/g, '');
  }

  

  static extractLetters(str: string): string {
    if (!str) {
      return '';
    }
    return str.replace(/[^a-zA-Z]/g, '');
  }

  

  static isValidEmail(email: string): boolean {
    if (!email) {
      return false;
    }

    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
  }

  

  static isValidPhone(phone: string): boolean {
    if (!phone) {
      return false;
    }

    const phoneRegex = /^1[3-9]\d{9}$/;
    return phoneRegex.test(phone.replace(/\s+/g, ''));
  }

  

  static randomString(length: number = 8): string {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    let result = '';

    for (let i = 0; i < length; i++) {
      result += chars.charAt(Math.floor(Math.random() * chars.length));
    }

    return result;
  }

  

  static formatNumber(num: number): string {
    return num.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  }

  

  static formatFileSize(bytes: number): string {
    if (bytes === 0) return '0 B';

    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));

    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
  }

  

  static formatDuration(seconds: number): string {
    if (seconds < 60) {
      return `${seconds}秒`;
    } else if (seconds < 3600) {
      const minutes = Math.floor(seconds / 60);
      const remainingSeconds = seconds % 60;
      return `${minutes}分${remainingSeconds > 0 ? `${remainingSeconds}秒` : ''}`;
    } else {
      const hours = Math.floor(seconds / 3600);
      const minutes = Math.floor((seconds % 3600) / 60);
      return `${hours}小时${minutes > 0 ? `${minutes}分` : ''}`;
    }
  }

  

  static maskString(str: string, visibleStart: number = 3, visibleEnd: number = 4, maskChar: string = '*'): string {
    if (!str || str.length <= visibleStart + visibleEnd) {
      return str || '';
    }

    const start = str.substring(0, visibleStart);
    const end = str.substring(str.length - visibleEnd);
    const middle = maskChar.repeat(str.length - visibleStart - visibleEnd);

    return start + middle + end;
  }

  

  static generateUUID(): string {
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c)=> {
      const r = Math.random() * 16 | 0;
      const v = c === 'x' ? r : (r & 0x3 | 0x8);
      return v.toString(16);
    });
  }
}

export default StringUtils;