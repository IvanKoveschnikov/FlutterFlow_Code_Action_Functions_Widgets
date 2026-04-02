const { Firestore } = require('@google-cloud/firestore');
const firestore = new Firestore();

exports.getUserDocument = async (req, res) => {
  // Enable CORS
  res.set('Access-Control-Allow-Origin', '*');

  if (req.method === 'OPTIONS') {
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
    return res.status(204).send('');
  }

  try {
    // Get userRef from either POST body or GET query
    const userRef = req.method === 'POST' 
      ? req.body.userRef 
      : req.query.userRef;

    if (!userRef) {
      return res.status(400).send('Missing userRef parameter');
    }

    // Fetch document
    const userDoc = await firestore.doc(userRef).get();
    
    if (!userDoc.exists) {
      return res.status(404).send('User not found');
    }

    // Return the full document data
    return res.status(200).json({
      id: userDoc.id,
      ...userDoc.data()
    });

  } catch (error) {
    console.error('Error:', error);
    return res.status(500).send('Error fetching user');
  }
};
