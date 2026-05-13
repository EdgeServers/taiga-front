// EdgeServers Tailwind config.
//
// Notes:
//   - prefix `tw-` so utility classes don't collide with Taiga's
//     existing SCSS (which already defines .flex, .relative, etc.).
//   - preflight disabled so Tailwind's CSS reset doesn't fight the
//     reset Taiga ships in styles/core/reset.scss. We can opt-in
//     per-page later by wrapping content in a class that applies
//     `@layer base` rules explicitly.
//   - content globs: every Jade + CoffeeScript template/controller.
//     Tailwind's tree-shaker scans these and only emits the utility
//     classes that actually appear.

module.exports = {
    prefix: 'tw-',
    content: [
        './app/**/*.jade',
        './app/**/*.html',
        './app/**/*.coffee',
    ],
    corePlugins: {
        preflight: false,
    },
    theme: {
        extend: {},
    },
    plugins: [],
};
