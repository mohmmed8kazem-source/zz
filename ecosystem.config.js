module.exports = {
  apps: [
    {
      name: "akademi",
      script: "server/index.cjs",
      instances: "max",
      exec_mode: "cluster",
      env: {
        NODE_ENV: "production",
        PORT: 5000,
      },
    },
  ],
};
