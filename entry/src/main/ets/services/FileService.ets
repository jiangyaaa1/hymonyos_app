import { common } from '@kit.AbilityKit';
import { fileIo as fs, picker, fileUri } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { filePreview } from '@kit.PreviewKit';
import { AttachmentRecord } from '../model/Models';
import { uid } from '../common/DateUtils';

export class FileService {
  private static async copy(context: common.UIAbilityContext, uri: string, name: string): Promise<string> {
    const directory = `${context.filesDir}/attachments`;
    if (!fs.accessSync(directory)) { fs.mkdirSync(directory); }
    const path = `${directory}/${uid()}-${name.replace(/[^a-zA-Z0-9.\u4e00-\u9fa5_-]/g, '_')}`;
    const source = await fs.open(uri, fs.OpenMode.READ_ONLY);
    try { await fs.copyFile(source.fd, path); } finally { await fs.close(source); }
    return path;
  }

  static async importDocument(context: common.UIAbilityContext, courseId: string): Promise<AttachmentRecord | undefined> {
    const documentPicker = new picker.DocumentViewPicker(context);
    const selected = await documentPicker.select({ maxSelectNumber: 1 });
    if (selected.length === 0) { return undefined; }
    const uri = selected[0];
    const decoded = decodeURIComponent(uri.split('/').pop() || '学习资料');
    const title = decoded.split('?')[0];
    const path = await FileService.copy(context, uri, title);
    const record = new AttachmentRecord();
    record.id = uid(); record.title = title; record.path = path; record.courseId = courseId;
    record.size = (await fs.stat(path)).size; record.createdAt = Date.now();
    const extension = title.split('.').pop()?.toLowerCase() || '';
    if (extension === 'pdf') { record.mimeType = 'application/pdf'; }
    else if (extension === 'png') { record.mimeType = 'image/png'; }
    else if (extension === 'jpg' || extension === 'jpeg') { record.mimeType = 'image/jpeg'; }
    else if (extension === 'txt' || extension === 'md') { record.mimeType = 'text/plain'; }
    else if (extension === 'pptx') { record.mimeType = 'application/vnd.openxmlformats-officedocument.presentationml.presentation'; }
    else if (extension === 'ppt') { record.mimeType = 'application/vnd.ms-powerpoint'; }
    return record;
  }

  static async importPhoto(context: common.UIAbilityContext): Promise<string> {
    const photoPicker = new photoAccessHelper.PhotoViewPicker();
    const selected = await photoPicker.select({ MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE, maxSelectNumber: 1 });
    if (selected.photoUris.length === 0) { return ''; }
    const uri = selected.photoUris[0];
    const name = decodeURIComponent(uri.split('/').pop() || 'photo.jpg');
    return FileService.copy(context, uri, name);
  }

  static async preview(context: common.UIAbilityContext, attachment: AttachmentRecord): Promise<boolean> {
    const uri = fileUri.getUriFromPath(attachment.path);
    if (!await filePreview.canPreview(context, uri)) { return false; }
    await filePreview.openPreview(context, { title: attachment.title, uri: uri, mimeType: attachment.mimeType });
    return true;
  }
}
