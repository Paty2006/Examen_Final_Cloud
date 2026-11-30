/**
 * Billet 22 - Configuration Firebase. Console Firebase > Parametres du projet >
 * Vos applications > Web (</>) : coller ici les valeurs affichees.
 */
export const firebaseConfig = {
  apiKey:            "AIzaSyDdqwxnMvc1J-18LGX-QJZeZKE81USKMgs",
  authDomain:        "outil-marie-examen.firebaseapp.com",
  projectId:         "outil-marie-examen",
  storageBucket:     "outil-marie-examen.firebasestorage.app",
  messagingSenderId: "598644670237",
  appId:             "1:598644670237:web:daf98a7e4cc75f72cf6bf4"
};

/** Faux tant que la configuration est vide : l'application reste alors 100 % locale. */
export function isFirebaseConfigured(): boolean {
  return firebaseConfig.apiKey !== "";
}
