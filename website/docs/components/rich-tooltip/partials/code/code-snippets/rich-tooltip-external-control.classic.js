import Component from '@glimmer/component';
import { action } from '@ember/object';
import { tracked } from '@glimmer/tracking';

export default class LocalComponent extends Component {
  @tracked tooltipState = 'close';

  @action
  toggleTooltipState() {
    this.tooltipState = this.tooltipState === 'open' ? 'close' : 'open';
  }

  @action
  onOpen() {
    this.tooltipState = 'open';
  }

  @action
  onClose() {
    this.tooltipState = 'close';
  }
}
