import { Want } from '@kit.AbilityKit';
import { FormExtensionAbility, formBindingData } from '@kit.FormKit';
import { Repository } from '../data/Repository';
import { CardSnapshot, FormRegistration } from '../model/Models';
import { CardService } from '../services/CardService';

export default class TodayFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    const formId = String(want.parameters?.['ohos.extra.param.key.form_identity'] || '');
    this.register(formId).catch(() => console.error('桌面卡片注册失败'));
    return formBindingData.createFormBindingData(new CardSnapshot());
  }
  private async register(formId: string): Promise<void> {
    if (formId === '') { return; }
    await Repository.shared().open(this.context);
    const registration = new FormRegistration(); registration.id = formId;
    await Repository.shared().put<FormRegistration>('form', formId, registration);
    await CardService.refresh();
  }
  onUpdateForm(formId: string): void {
    this.register(formId).catch(() => console.error('桌面卡片更新失败'));
  }
  onRemoveForm(formId: string): void {
    this.remove(formId).catch(() => console.error('桌面卡片移除失败'));
  }
  private async remove(formId: string): Promise<void> {
    await Repository.shared().open(this.context);
    await Repository.shared().remove('form', formId);
  }
}
