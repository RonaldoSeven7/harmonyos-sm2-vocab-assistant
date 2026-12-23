

export class DateUtils {

  

  static formatDate(date: Date, format: string = 'yyyy-MM-dd HH:mm:ss'): string {
    const year = date.getFullYear();
    const month = date.getMonth() + 1;
    const day = date.getDate();
    const hour = date.getHours();
    const minute = date.getMinutes();
    const second = date.getSeconds();

    const pad = (num: number): string => num.toString().padStart(2, '0');

    return format
      .replace('yyyy', year.toString())
      .replace('MM', pad(month))
      .replace('dd', pad(day))
      .replace('HH', pad(hour))
      .replace('mm', pad(minute))
      .replace('ss', pad(second));
  }

  

  static formatRelativeTime(date: Date): string {
    const now = new Date();
    const diffMs = now.getTime() - date.getTime();
    const diffSec = Math.floor(diffMs / 1000);
    const diffMin = Math.floor(diffSec / 60);
    const diffHour = Math.floor(diffMin / 60);
    const diffDay = Math.floor(diffHour / 24);

    if (diffSec < 60) {
      return '刚刚';
    } else if (diffMin < 60) {
      return `${diffMin}分钟前`;
    } else if (diffHour < 24) {
      return `${diffHour}小时前`;
    } else if (diffDay === 1) {
      return '昨天';
    } else if (diffDay < 7) {
      return `${diffDay}天前`;
    } else {
      return DateUtils.formatDate(date, 'yyyy-MM-dd');
    }
  }

  

  static isSameDay(date1: Date, date2: Date): boolean {
    return (
      date1.getFullYear() === date2.getFullYear() &&
        date1.getMonth() === date2.getMonth() &&
        date1.getDate() === date2.getDate()
    );
  }

  

  static getTodayString(): string {
    return DateUtils.formatDate(new Date(), 'yyyy-MM-dd');
  }

  

  static getYesterdayString(): string {
    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);
    return DateUtils.formatDate(yesterday, 'yyyy-MM-dd');
  }

  

  static getTomorrowString(): string {
    const tomorrow = new Date();
    tomorrow.setDate(tomorrow.getDate() + 1);
    return DateUtils.formatDate(tomorrow, 'yyyy-MM-dd');
  }

  

  static getDaysBetween(date1: Date, date2: Date): number {
    const time1 = date1.getTime();
    const time2 = date2.getTime();
    const diffMs = Math.abs(time2 - time1);
    return Math.floor(diffMs / (1000 * 60 * 60 * 24));
  }

  

  static addDays(date: Date, days: number): Date {
    const result = new Date(date);
    result.setDate(result.getDate() + days);
    return result;
  }
  

  static addMonths(date: Date, months: number): Date {
    const result = new Date(date);
    result.setMonth(result.getMonth() + months);
    return result;
  }
  

  static getChineseDayOfWeek(date: Date): string {
    const days = ['日', '一', '二', '三', '四', '五', '六'];
    return `星期${days[date.getDay()]}`;
  }

  

  static getChineseMonth(date: Date): string {
    const months = [
      '一月', '二月', '三月', '四月', '五月', '六月',
      '七月', '八月', '九月', '十月', '十一月', '十二月'
    ];
    return months[date.getMonth()];
  }

  

  static getGreeting(): string {
    const hour = new Date().getHours();
    if (hour < 6) {
      return '凌晨好';
    } else if (hour < 9) {
      return '早上好';
    } else if (hour < 12) {
      return '上午好';
    } else if (hour < 14) {
      return '中午好';
    } else if (hour < 18) {
      return '下午好';
    } else if (hour < 22) {
      return '晚上好';
    } else {
      return '夜深了';
    }
  }

  

  static getDaysInMonth(year: number, month: number): number {
    return new Date(year, month + 1, 0).getDate();
  }

  

  static getFirstDayOfMonth(year: number, month: number): number {
    return new Date(year, month, 1).getDay();
  }

  

  static parseDate(dateStr: string): Date | null {
    if (!dateStr) return null;

    const isoDate = new Date(dateStr);
    if (!isNaN(isoDate.getTime())) {
      return isoDate;
    }

    const match = dateStr.match(/^(\d{4})-(\d{2})-(\d{2})$/);
    if (match) {
      const year = parseInt(match[1]);
      const month = parseInt(match[2]) - 1;
      const day = parseInt(match[3]);
      return new Date(year, month, day);
    }

    return null;
  }

  

  static getTimestamp(): number {
    return Date.now();
  }
}

export default DateUtils;