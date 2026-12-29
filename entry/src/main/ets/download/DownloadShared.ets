/**
 * Copyright (C) 2026 MC4HOS Contributors
 * SPDX-License-Identifier: MPL-2.0-no-copyleft-exception
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at https://mozilla.org/MPL/2.0/.
 */

import fs from '@ohos.file.fs';
import cryptoFramework from '@ohos.security.cryptoFramework';
import emitter from '@ohos.events.emitter';

/**
 * Shared types and helpers for the download pipeline.
 *
 * Lives in its own module because @Concurrent taskpool workers may only
 * reference *imported* variables — module-scope helpers in the worker's own
 * file are not serializable into the worker program.
 */

export interface DownloadSpec {
  url: string;
  destPath: string;
  sha1?: string;
  sizeBytes?: number;
  label?: string;
}

export interface DownloadResult {
  spec: DownloadSpec;
  ok: boolean;
  httpCode: number;
  error?: string;
}

export interface DownloadProgressEvent {
  label: string;
  received: number;
  total: number;
  finished: boolean;
  failed: boolean;
}

export const DL_PROGRESS_EVENT_ID: number = 0x4D430002;

export function emitProgress(event: DownloadProgressEvent): void {
  emitter.emit({
    eventId: DL_PROGRESS_EVENT_ID,
    priority: emitter.EventPriority.IMMEDIATE
  }, { data: {
    label: event.label,
    received: event.received,
    total: event.total,
    finished: event.finished,
    failed: event.failed
  } } as emitter.EventData);
}

export function ensureParentDir(path: string): void {
  const idx: number = path.lastIndexOf('/');
  if (idx > 0) {
    const dir: string = path.substring(0, idx);
    if (!fs.accessSync(dir)) {
      fs.mkdirSync(dir, true);
    }
  }
}

export function specLabel(spec: DownloadSpec): string {
  if (spec.label !== undefined && spec.label.length > 0) {
    return spec.label;
  }
  const idx: number = spec.url.lastIndexOf('/');
  return idx >= 0 ? spec.url.substring(idx + 1) : spec.url;
}

async function digestHexOf(path: string, algorithm: string): Promise<string> {
  const md: cryptoFramework.Md = cryptoFramework.createMd(algorithm);
  const stat: fs.Stat = await fs.stat(path);
  const buf: ArrayBuffer = new ArrayBuffer(1024 * 512);
  const file: fs.File = await fs.open(path, fs.OpenMode.READ_ONLY);
  try {
    for (let offset = 0; offset < stat.size; offset += buf.byteLength) {
      const toRead: number = Math.min(buf.byteLength, stat.size - offset);
      const len: number = await fs.read(file.fd, buf, { offset: offset, length: toRead });
      await md.update({ data: new Uint8Array(buf.slice(0, len)) });
    }
  } finally {
    await fs.close(file);
  }
  const digest: cryptoFramework.DataBlob = await md.digest();
  const bytes: Uint8Array = digest.data;
  let hex: string = '';
  for (let i = 0; i < bytes.length; i++) {
    hex += (bytes[i] < 16 ? '0' : '') + bytes[i].toString(16);
  }
  return hex;
}

export async function sha1HexOf(path: string): Promise<string> {
  return digestHexOf(path, 'SHA1');
}

export async function sha256HexOf(path: string): Promise<string> {
  return digestHexOf(path, 'SHA256');
}

/** Verify a downloaded file against every checksum/size supplied by metadata. */
export async function verifyChecksum(path: string, spec: DownloadSpec): Promise<string | null> {
  const stat: fs.Stat = fs.statSync(path);
  if (stat.size <= 0) {
    return 'empty file';
  }
  if (spec.sizeBytes !== undefined && spec.sizeBytes > 0 && stat.size !== spec.sizeBytes) {
    return `size mismatch: expected ${spec.sizeBytes}, got ${stat.size}`;
  }
  if (spec.sha1 === undefined || spec.sha1.length === 0) {
    return spec.sizeBytes === undefined || spec.sizeBytes <= 0
      ? 'no checksum or size metadata' : null;
  }
  if (!/^[0-9a-f]{40}$/i.test(spec.sha1)) {
    return `invalid sha1 metadata: ${spec.sha1}`;
  }
  const actual: string = await sha1HexOf(path);
  if (actual !== spec.sha1.toLowerCase()) {
    return `sha1 mismatch: expected ${spec.sha1}, got ${actual}`;
  }
  return null;
}
