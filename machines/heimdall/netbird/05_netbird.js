'use strict';
'require baseclass';
'require fs';

return baseclass.extend({
  title: _('NetBird'),

  async load() {
    try {
      const result = await fs.exec('/usr/libexec/heimdall-netbird-status');
      return result.code === 0 ? result.stdout.trim() : null;
    } catch {
      return null;
    }
  },

  render(status) {
    switch (status) {
      case 'Connected':
        return E('p', {}, _('Connected'));
      case 'Connecting':
        return E('p', {}, _('Connecting…'));
      case 'NeedsLogin':
      case 'LoginFailed':
      case 'SessionExpired':
        return E('div', { class: 'alert-message warning' },
          _('NetBird login required. Enroll Heimdall over SSH with a one-off setup key assigned to homelab-router.'));
      case 'Idle':
        return E('p', {}, _('NetBird is idle. Run netbird up over SSH to connect.'));
      default:
        return E('div', { class: 'alert-message warning' },
          _('Cannot read NetBird status. Check the service under System → Startup.'));
    }
  }
});
