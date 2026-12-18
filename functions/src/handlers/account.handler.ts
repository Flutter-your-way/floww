import {Request, Response} from "express";
import {getAuth} from "firebase-admin/auth";
import {
  CollectionReference,
  DocumentData,
  DocumentReference,
  FieldValue,
  QuerySnapshot,
} from "firebase-admin/firestore";
import {getStorage} from "firebase-admin/storage";
import {logger} from "firebase-functions";
import {ApiError, sendData} from "../common/api.error";
import {
  aiUsageCollection,
  firestore,
  onboardingDetailsCollection,
  storeEventsCollection,
  usersCollection,
  waveRatingsCollection,
  wearableLinksCollection,
  wearableStatesCollection,
} from "../constants/collections";
import {revenueCatSecretKey} from "../constants/secrets";
import {deleteCustomer} from "../helpers/revenuecat.helper";
import {DELETION_FLAG} from "../helpers/user.clock.helper";

const AUTH_USER_NOT_FOUND = "auth/user-not-found";
const USER_STORAGE_PREFIXES = ["food_images", "avatars"];

const ownedBy = (
  collection: CollectionReference,
  field: string,
  uid: string,
): Promise<QuerySnapshot> => collection.where(field, "==", uid).get();

const deleteAll = async (refs: DocumentReference[]): Promise<void> => {
  if (refs.length === 0) return;
  const writer = firestore.bulkWriter();
  refs.forEach((ref) => writer.delete(ref));
  await writer.close();
};

const anonymizedStoreEvent = (
  data: DocumentData,
  uid: string,
): DocumentData => ({
  email: null,
  ...(data.uid === uid ? {uid: null} : {}),
  ...(data.originalUid === uid ? {originalUid: null} : {}),
  ...(Array.isArray(data.transferredFrom) ?
    {transferredFrom: FieldValue.arrayRemove(uid)} :
    {}),
  ...(Array.isArray(data.transferredTo) ?
    {transferredTo: FieldValue.arrayRemove(uid)} :
    {}),
});

const anonymizeStoreEvents = async (uid: string): Promise<void> => {
  const snapshots = await Promise.all([
    ownedBy(storeEventsCollection, "uid", uid),
    ownedBy(storeEventsCollection, "originalUid", uid),
    storeEventsCollection.where("transferredFrom", "array-contains", uid).get(),
    storeEventsCollection.where("transferredTo", "array-contains", uid).get(),
  ]);
  const docs = new Map(snapshots
    .flatMap((snapshot) => snapshot.docs)
    .map((doc) => [doc.id, doc]));
  if (docs.size === 0) return;
  const writer = firestore.bulkWriter();
  docs.forEach((doc) =>
    writer.update(doc.ref, anonymizedStoreEvent(doc.data(), uid)));
  await writer.close();
};

const wipeTopLevelData = async (uid: string): Promise<void> => {
  const snapshots = await Promise.all([
    ownedBy(aiUsageCollection, "userId", uid),
    ownedBy(waveRatingsCollection, "userId", uid),
    ownedBy(wearableLinksCollection, "uid", uid),
    ownedBy(wearableStatesCollection, "uid", uid),
  ]);
  await deleteAll([
    onboardingDetailsCollection.doc(uid),
    ...snapshots.flatMap((snapshot) => snapshot.docs.map((doc) => doc.ref)),
  ]);
  await anonymizeStoreEvents(uid);
};

const wipeStorage = async (uid: string): Promise<void> => {
  const bucket = getStorage().bucket();
  await Promise.all(USER_STORAGE_PREFIXES.map((prefix) =>
    bucket.deleteFiles({prefix: `${prefix}/${uid}/`})));
};

export const handleDeleteAccount = async (req: Request, res: Response) => {
  const uid = req.user.uid;

  try {
    await usersCollection.doc(uid).set(
      {[DELETION_FLAG]: new Date().toISOString()},
      {merge: true},
    );
    await firestore.recursiveDelete(usersCollection.doc(uid));
    await wipeTopLevelData(uid);
  } catch (error) {
    logger.error("handleDeleteAccount: data wipe failed", {uid, error});
    throw new ApiError("INTERNAL", "Could not delete your data.");
  }

  try {
    await wipeStorage(uid);
  } catch (error) {
    logger.error("handleDeleteAccount: storage wipe failed", {uid, error});
    throw new ApiError("INTERNAL", "Could not delete your photos.");
  }

  try {
    await deleteCustomer(uid, revenueCatSecretKey.value());
  } catch (error) {
    logger.error("handleDeleteAccount: store customer delete failed", {
      uid,
      error,
    });
  }

  try {
    await getAuth().deleteUser(uid);
  } catch (error) {
    const code = (error as {code?: string}).code;
    if (code !== AUTH_USER_NOT_FOUND) {
      logger.error("handleDeleteAccount: auth delete failed", {uid, error});
      throw new ApiError("INTERNAL", "Could not delete your account.");
    }
  }

  sendData(res, {deleted: true});
};
