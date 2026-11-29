import { Injectable, Logger } from '@nestjs/common';
import * as admin from 'firebase-admin';
import { UsersService } from '../users/users.service';

/**
 * Thin wrapper around Firebase Admin Messaging.
 * All methods fail silently — a push failure must never crash a request.
 */
@Injectable()
export class FcmService {
  private readonly logger = new Logger(FcmService.name);

  constructor(private readonly usersService: UsersService) {}

  /**
   * Send a push notification to a single user.
   * Looks up the user's FCM token from the database.
   */
  async sendToUser(
    userId: string,
    title: string,
    body: string,
    data?: Record<string, string>,
  ): Promise<void> {
    try {
      const user = await this.usersService.findById(userId);
      if (!user.fcmToken) return;
      await this._send(user.fcmToken, title, body, data);
    } catch (error) {
      this.logger.warn(`FCM sendToUser failed for ${userId}: ${error?.message}`);
    }
  }

  /**
   * Send a push notification to multiple FCM tokens (broadcast).
   */
  async sendToMultiple(
    tokens: string[],
    title: string,
    body: string,
    data?: Record<string, string>,
  ): Promise<void> {
    if (!tokens.length) return;
    // sendEachForMulticast accepts up to 500 tokens per call
    const chunks = this._chunk(tokens, 500);
    for (const chunk of chunks) {
      try {
        const response = await admin.messaging().sendEachForMulticast({
          tokens: chunk,
          notification: { title, body },
          data,
          android: {
            priority: 'high',
            notification: { channelId: 'campuscore_default' },
          },
          apns: {
            payload: { aps: { badge: 1, sound: 'default' } },
          },
        });
        this.logger.debug(
          `FCM multicast: ${response.successCount} sent, ${response.failureCount} failed`,
        );
      } catch (error) {
        this.logger.warn(`FCM sendToMultiple failed: ${error?.message}`);
      }
    }
  }

  /** Internal: send to a single token */
  private async _send(
    token: string,
    title: string,
    body: string,
    data?: Record<string, string>,
  ): Promise<void> {
    try {
      await admin.messaging().send({
        token,
        notification: { title, body },
        data,
        android: {
          priority: 'high',
          notification: { channelId: 'campuscore_default' },
        },
        apns: {
          payload: { aps: { badge: 1, sound: 'default' } },
        },
      });
      this.logger.debug(`FCM push sent to ${token.substring(0, 20)}…`);
    } catch (error) {
      this.logger.warn(`FCM push failed: ${error?.message}`);
    }
  }

  private _chunk<T>(arr: T[], size: number): T[][] {
    const chunks: T[][] = [];
    for (let i = 0; i < arr.length; i += size) {
      chunks.push(arr.slice(i, i + size));
    }
    return chunks;
  }
}
