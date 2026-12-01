BEGIN;

CREATE TABLE clients (
    id text PRIMARY KEY CHECK (btrim(id) <> ''),
    name text NOT NULL CHECK (btrim(name) <> ''),
    contact text NOT NULL CHECK (btrim(contact) <> '')
);

CREATE TABLE orders (
    id text PRIMARY KEY CHECK (btrim(id) <> ''),
    client_id text NOT NULL REFERENCES clients(id) ON DELETE RESTRICT,
    title text NOT NULL CHECK (btrim(title) <> ''),
    goal text,
    audience text,
    format text,
    contact text,
    budget numeric(14,2) CHECK (budget > 0 AND budget <> 'NaN'::numeric),
    deadline date,
    status text NOT NULL CHECK (status IN ('new', 'in_progress', 'completed', 'cancelled'))
);

CREATE TABLE employees (
    id text PRIMARY KEY CHECK (btrim(id) <> ''),
    name text NOT NULL CHECK (btrim(name) <> ''),
    specialty text NOT NULL CHECK (btrim(specialty) <> '')
);

CREATE TABLE order_members (
    order_id text NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    employee_id text NOT NULL REFERENCES employees(id) ON DELETE RESTRICT,
    project_role text NOT NULL CHECK (btrim(project_role) <> ''),
    PRIMARY KEY (order_id, employee_id)
);

CREATE TABLE stages (
    id text PRIMARY KEY CHECK (btrim(id) <> ''),
    order_id text NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
    name text NOT NULL CHECK (btrim(name) <> ''),
    status text NOT NULL CHECK (status IN ('planned', 'in_progress', 'review', 'approved', 'completed'))
);

CREATE TABLE materials (
    id text PRIMARY KEY CHECK (btrim(id) <> ''),
    stage_id text NOT NULL REFERENCES stages(id) ON DELETE RESTRICT,
    name text NOT NULL CHECK (btrim(name) <> '')
);

CREATE TABLE material_versions (
    id text PRIMARY KEY CHECK (btrim(id) <> ''),
    material_id text NOT NULL REFERENCES materials(id) ON DELETE RESTRICT,
    number integer NOT NULL CHECK (number > 0),
    url text NOT NULL CHECK (btrim(url) <> ''),
    review_status text NOT NULL CHECK (review_status IN ('pending', 'passed', 'failed')),
    UNIQUE (material_id, number)
);

CREATE TABLE comments (
    id text PRIMARY KEY CHECK (btrim(id) <> ''),
    version_id text NOT NULL REFERENCES material_versions(id) ON DELETE RESTRICT,
    text text NOT NULL CHECK (btrim(text) <> ''),
    status text NOT NULL CHECK (status IN ('open', 'resolved'))
);

CREATE TABLE tasks (
    id text PRIMARY KEY CHECK (btrim(id) <> ''),
    stage_id text NOT NULL REFERENCES stages(id) ON DELETE RESTRICT,
    employee_id text NOT NULL REFERENCES employees(id) ON DELETE RESTRICT,
    title text NOT NULL CHECK (btrim(title) <> ''),
    deadline date NOT NULL,
    status text NOT NULL CHECK (status IN ('todo', 'in_progress', 'done', 'cancelled')),
    required boolean NOT NULL,
    comment_id text REFERENCES comments(id) ON DELETE RESTRICT
);

CREATE TABLE task_materials (
    task_id text NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    material_id text NOT NULL REFERENCES materials(id) ON DELETE RESTRICT,
    PRIMARY KEY (task_id, material_id)
);

CREATE TABLE approvals (
    id text PRIMARY KEY CHECK (btrim(id) <> ''),
    version_id text NOT NULL REFERENCES material_versions(id) ON DELETE RESTRICT,
    decision text NOT NULL CHECK (decision IN ('approved', 'changes_requested', 'rejected')),
    decided_on date NOT NULL
);

CREATE INDEX stages_order_idx ON stages(order_id);
CREATE INDEX tasks_stage_idx ON tasks(stage_id);
CREATE INDEX tasks_open_deadline_idx ON tasks(deadline, id) WHERE status IN ('todo', 'in_progress');
CREATE INDEX comments_version_idx ON comments(version_id);
COMMIT;
