import mongoose, { Schema, Document, Model } from 'mongoose';

export interface IAuditLog extends Document {
  actor: string;
  actorRole: string;
  action: string;
  module: 'students' | 'institutions' | 'habits' | 'store' | 'avatar' | 'squads' | 'auth' | 'system';
  severity: 'info' | 'warning' | 'critical';
  details: string;
  ipAddress?: string;
  metadata?: Record<string, any>;
  createdAt: Date;
}

const AuditLogSchema: Schema<IAuditLog> = new Schema(
  {
    actor: {
      type: String,
      required: true,
      default: 'system',
    },
    actorRole: {
      type: String,
      default: 'admin',
    },
    action: {
      type: String,
      required: true,
    },
    module: {
      type: String,
      enum: ['students', 'institutions', 'habits', 'store', 'avatar', 'squads', 'auth', 'system'],
      default: 'system',
    },
    severity: {
      type: String,
      enum: ['info', 'warning', 'critical'],
      default: 'info',
    },
    details: {
      type: String,
      required: true,
    },
    ipAddress: {
      type: String,
      default: '127.0.0.1',
    },
    metadata: {
      type: Schema.Types.Mixed,
      default: {},
    },
  },
  {
    timestamps: { createdAt: true, updatedAt: false },
  }
);

export const AuditLog: Model<IAuditLog> =
  mongoose.models.AuditLog || mongoose.model<IAuditLog>('AuditLog', AuditLogSchema);

export default AuditLog;
