import Component from '@glimmer/component';
import { action } from '@ember/object';
import { tracked } from '@glimmer/tracking';

export default class LocalComponent extends Component {
  @tracked dropdownState = 'close';

  @action
  toggleDropdownState() {
    this.dropdownState = this.dropdownState === 'open' ? 'close' : 'open';
  }

  @action
  onOpen() {
    this.dropdownState = 'open';
  }

  @action
  onClose() {
    this.dropdownState = 'close';
  }
}
