export interface CallingNote {
  id: string;
  client_id: string;
  comment: string;
  author_id: string | null;
  author_role: "admin" | "staff" | null;
  author_name: string | null;
  created_at: string;
}

export type NoteAuthor = Pick<CallingNote, "author_id" | "author_role" | "author_name">;

/** Embed for crm_clients selects. RLS decides which notes come back. */
export const NOTES_EMBED = "calling_notes:crm_calling_notes(*)";

export const sortNotes = (notes: CallingNote[]) =>
  [...notes].sort((a, b) => new Date(b.created_at).getTime() - new Date(a.created_at).getTime());

/** Splits `calling_comment` off new lead rows. Ids are set here so each note can point at its lead. */
export function splitLeadNotes<T extends { calling_comment?: string | null }>(rows: T[], author: NoteAuthor) {
  const notes: (NoteAuthor & { client_id: string; comment: string })[] = [];
  const leads = rows.map(({ calling_comment, ...lead }) => {
    const id = crypto.randomUUID();
    const comment = calling_comment?.trim();
    if (comment) notes.push({ client_id: id, comment, ...author });
    return { ...lead, id };
  });
  return { leads, notes };
}
