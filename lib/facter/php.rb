# Simple facts to get PHP version, *after* PHP is installed.
# Mostly useful for reporting and inventory, not so much from Puppet manifests.

php_version = Facter::Util::Resolution.exec('/usr/bin/env php -r "echo PHP_VERSION;" 2>/dev/null')

# PHP uses semantic versioning x.y.z
if php_version =~ /^\d+\.\d+\.\d+$/
  php_majversion = php_version[/^\d+/]
  php_minversion = php_version[/^\d+\.\d+/]

  # PHP 7.x is EOL and gets backported security fixes which don't change the
  # version, so append the leading number of the release of the RPM package
  # providing the binary, e.g. 7.4.33-12 for 12.el9.remi, to be able to tell
  # which fixes are present.
  if php_majversion == '7'
    php_bin = Facter::Util::Resolution.which('php')
    if php_bin && Facter::Util::Resolution.which('rpm')
      php_release = Facter::Util::Resolution.exec("rpm -qf --queryformat '%{RELEASE}\\n' #{File.realpath(php_bin)} 2>/dev/null").to_s.lines.first.to_s[/\A\d+/]
      php_version = "#{php_version}-#{php_release}" if php_release
    end
  end

  Facter.add(:php_version) { setcode { php_version } }
  Facter.add(:php_majversion) { setcode { php_majversion } }
  Facter.add(:php_minversion) { setcode { php_minversion } }
end
