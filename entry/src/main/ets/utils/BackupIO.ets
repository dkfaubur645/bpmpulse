import { common } from '@kit.AbilityKit';
import { fileIo as fs, picker } from '@kit.CoreFileKit';
import { util } from '@kit.ArkTS';

/**
 * 备份文件的读写。
 * 导出复用 ShareUtils.shareTextFile（系统分享面板里可选"保存到文件"），
 * 导入走系统文件选择器 + 沙箱授权 URI 读取，不需要任何额外权限。
 */

/** 读取授权 URI 的 UTF-8 文本 */
export async function readTextFromUri(uri: string): Promise<string> {
  const file: fs.File = await fs.open(uri, fs.OpenMode.READ_ONLY);
  try {
    const size: number = (await fs.stat(file.fd)).size;
    if (size <= 0) {
      return '';
    }
    const buffer: ArrayBuffer = new ArrayBuffer(size);
    await fs.read(file.fd, buffer);
    return util.TextDecoder.create('utf-8').decodeToString(new Uint8Array(buffer));
  } finally {
    await fs.close(file);
  }
}

/**
 * 让用户选择一个 JSON 备份文件并读出文本。
 * 用户取消选择时返回 null（不是错误）。
 */
export async function pickBackupText(context: common.UIAbilityContext): Promise<string | null> {
  const options = new picker.DocumentSelectOptions();
  options.maxSelectNumber = 1;
  options.fileSuffixFilters = ['备份文件 (.json)|.json'];
  const documentPicker = new picker.DocumentViewPicker(context);
  const uris: string[] = await documentPicker.select(options);
  if (uris.length === 0) {
    return null;
  }
  return readTextFromUri(uris[0]);
}
