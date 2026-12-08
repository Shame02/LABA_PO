// Clears the load_testing database before each run (run from the app folder)
const { MongoClient } = require('mongodb');
MongoClient.connect('mongodb://127.0.0.1:27017', { useUnifiedTopology: true }, (err, client) => {
  if (err) { console.error(err); process.exit(1); }
  client.db('load_testing').dropDatabase((e) => {
    console.log(e ? 'drop failed: ' + e : 'database load_testing cleared');
    client.close();
  });
});
